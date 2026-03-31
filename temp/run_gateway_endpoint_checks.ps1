$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Net.Http

$baseUrl = "http://localhost:8080"
$reportPath = Join-Path $PSScriptRoot "..\\reports\\endpoint-report-2026-03-27.md"
$sampleFile = Join-Path $PSScriptRoot "sample-prescription.pdf"
$results = New-Object System.Collections.Generic.List[object]

function Add-Result {
    param(
        [string]$Method,
        [string]$Path,
        [bool]$Success,
        [string]$Status,
        [string]$Details
    )

    $results.Add([PSCustomObject]@{
        Method = $Method
        Path = $Path
        Success = $Success
        Status = $Status
        Details = $Details
    }) | Out-Null
}

function Invoke-Json {
    param(
        [string]$Method,
        [string]$Path,
        [object]$Body = $null,
        [hashtable]$Headers = @{}
    )

    $uri = "$baseUrl$Path"
    $params = @{
        Method = $Method
        Uri = $uri
        Headers = $Headers
    }

    if ($null -ne $Body) {
        $params.ContentType = "application/json"
        $params.Body = ($Body | ConvertTo-Json -Depth 10)
    }

    return Invoke-RestMethod @params
}

function Invoke-Upload {
    param(
        [string]$Path,
        [string]$BearerToken,
        [string]$FilePath
    )

    $uri = "$baseUrl$Path"
    $handler = New-Object System.Net.Http.HttpClientHandler
    $client = New-Object System.Net.Http.HttpClient($handler)
    $content = New-Object System.Net.Http.MultipartFormDataContent

    $bytes = [System.IO.File]::ReadAllBytes($FilePath)
    $fileContent = New-Object System.Net.Http.ByteArrayContent -ArgumentList @(, $bytes)
    $fileContent.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::Parse("application/pdf")
    $content.Add($fileContent, "file", [System.IO.Path]::GetFileName($FilePath))
    $client.DefaultRequestHeaders.Authorization =
        New-Object System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", $BearerToken)

    $response = $client.PostAsync($uri, $content).Result
    $payload = $response.Content.ReadAsStringAsync().Result

    if (-not $response.IsSuccessStatusCode) {
        throw "Upload failed: $([int]$response.StatusCode) $payload"
    }

    return $payload | ConvertFrom-Json
}

$timestamp = Get-Date -Format "yyyyMMddHHmmss"
$signupEmail = "gateway$timestamp@pharmacy.com"
$signupMobile = "9" + $timestamp.Substring($timestamp.Length - 9)
$adminToken = $null
$customerToken = $null
$orderCustomerToken = $null
$createdMedicineId = $null
$uploadedPrescriptionId = 103
$addressId = $null
$order1Id = $null
$order2Id = $null
$cartItemId = $null

try {
    $signup = Invoke-Json -Method "Post" -Path "/api/auth/signup" -Body @{
        name = "Gateway User"
        email = $signupEmail
        mobile = $signupMobile
        password = "vikash123"
        address = "Gateway Test Address"
    }
    Add-Result "POST" "/api/auth/signup" $true "200" "Created user $($signup.email)"
} catch {
    Add-Result "POST" "/api/auth/signup" $false "ERROR" $_.Exception.Message
}

try {
    $login = Invoke-Json -Method "Post" -Path "/api/auth/login" -Body @{
        email = "admin@pharmacy.com"
        password = "vikash123"
    }
    $adminToken = $login.token
    Add-Result "POST" "/api/auth/login" $true "200" "Admin login succeeded"
} catch {
    Add-Result "POST" "/api/auth/login" $false "ERROR" $_.Exception.Message
    throw
}

try {
    $customerLogin = Invoke-Json -Method "Post" -Path "/api/auth/login" -Body @{
        email = "customer1@pharmacy.com"
        password = "vikash123"
    }
    $customerToken = $customerLogin.token
    Add-Result "POST" "/api/auth/login" $true "200" "Customer login succeeded"
} catch {
    Add-Result "POST" "/api/auth/login" $false "ERROR" $_.Exception.Message
    throw
}

try {
    $orderCustomerLogin = Invoke-Json -Method "Post" -Path "/api/auth/login" -Body @{
        email = "customer2@pharmacy.com"
        password = "vikash123"
    }
    $orderCustomerToken = $orderCustomerLogin.token
    Add-Result "POST" "/api/auth/login" $true "200" "Order customer login succeeded"
} catch {
    Add-Result "POST" "/api/auth/login" $false "ERROR" $_.Exception.Message
    throw
}

$adminHeaders = @{ Authorization = "Bearer $adminToken" }
$customerHeaders = @{ Authorization = "Bearer $customerToken" }
$orderHeaders = @{ Authorization = "Bearer $orderCustomerToken" }

foreach ($authCall in @(
    @{ Method = "Get"; Path = "/api/auth/me"; Headers = $customerHeaders; Label = "Customer profile loaded" },
    @{ Method = "Get"; Path = "/api/admin/users"; Headers = $adminHeaders; Label = "Admin user list loaded" },
    @{ Method = "Get"; Path = "/api/admin/users/11"; Headers = $adminHeaders; Label = "Fetched customer1 user" }
)) {
    try {
        $null = Invoke-Json -Method $authCall.Method -Path $authCall.Path -Headers $authCall.Headers
        Add-Result $authCall.Method.ToUpper() $authCall.Path $true "200" $authCall.Label
    } catch {
        Add-Result $authCall.Method.ToUpper() $authCall.Path $false "ERROR" $_.Exception.Message
    }
}

try {
    $updatedUser = Invoke-Json -Method "Put" -Path "/api/admin/users/12" -Headers $adminHeaders -Body @{
        role = "CUSTOMER"
        active = $true
    }
    Add-Result "PUT" "/api/admin/users/12" $true "200" "Updated user 12 role/status"
} catch {
    Add-Result "PUT" "/api/admin/users/12" $false "ERROR" $_.Exception.Message
}

foreach ($catalogCall in @(
    @{ Method = "Get"; Path = "/api/catalog/categories"; Headers = @{}; Label = "Fetched categories" },
    @{ Method = "Get"; Path = "/api/catalog/categories/1"; Headers = @{}; Label = "Fetched category 1" },
    @{ Method = "Get"; Path = "/api/catalog/medicines"; Headers = @{}; Label = "Fetched medicines" },
    @{ Method = "Get"; Path = "/api/catalog/medicines/1"; Headers = @{}; Label = "Fetched medicine 1" }
)) {
    try {
        $null = Invoke-Json -Method $catalogCall.Method -Path $catalogCall.Path -Headers $catalogCall.Headers
        Add-Result $catalogCall.Method.ToUpper() $catalogCall.Path $true "200" $catalogCall.Label
    } catch {
        Add-Result $catalogCall.Method.ToUpper() $catalogCall.Path $false "ERROR" $_.Exception.Message
    }
}

try {
    $createdMedicine = Invoke-Json -Method "Post" -Path "/api/catalog/medicines" -Headers $adminHeaders -Body @{
        name = "Gateway Test Medicine $timestamp"
        description = "Created during automated gateway verification"
        categoryId = 1
        manufacturer = "Gateway Labs"
        price = 77.25
        stock = 40
        requiresPrescription = $false
        imageUrl = "https://example.com/images/gateway-test.jpg"
        dosageInfo = "One tablet daily"
        sideEffects = "None reported"
    }
    $createdMedicineId = $createdMedicine.id
    Add-Result "POST" "/api/catalog/medicines" $true "200" "Created medicine id $createdMedicineId"
} catch {
    Add-Result "POST" "/api/catalog/medicines" $false "ERROR" $_.Exception.Message
}

if ($createdMedicineId) {
    try {
        $null = Invoke-Json -Method "Put" -Path "/api/catalog/medicines/$createdMedicineId" -Headers $adminHeaders -Body @{
            name = "Gateway Updated Medicine $timestamp"
            description = "Updated during automated gateway verification"
            categoryId = 1
            manufacturer = "Gateway Labs"
            price = 79.50
            stock = 55
            requiresPrescription = $false
            imageUrl = "https://example.com/images/gateway-test-updated.jpg"
            dosageInfo = "Two tablets daily"
            sideEffects = "Mild fatigue"
        }
        Add-Result "PUT" "/api/catalog/medicines/$createdMedicineId" $true "200" "Updated created medicine"
    } catch {
        Add-Result "PUT" "/api/catalog/medicines/$createdMedicineId" $false "ERROR" $_.Exception.Message
    }

    try {
        $null = Invoke-Json -Method "Delete" -Path "/api/catalog/medicines/$createdMedicineId" -Headers $adminHeaders
        Add-Result "DELETE" "/api/catalog/medicines/$createdMedicineId" $true "200" "Soft-deleted created medicine"
    } catch {
        Add-Result "DELETE" "/api/catalog/medicines/$createdMedicineId" $false "ERROR" $_.Exception.Message
    }
}

try {
    $uploadedPrescription = Invoke-Upload -Path "/api/catalog/prescriptions/upload" -BearerToken $customerToken -FilePath $sampleFile
    $uploadedPrescriptionId = $uploadedPrescription.id
    Add-Result "POST" "/api/catalog/prescriptions/upload" $true "200" "Uploaded prescription id $uploadedPrescriptionId"
} catch {
    Add-Result "POST" "/api/catalog/prescriptions/upload" $false "ERROR" $_.Exception.Message
}

foreach ($prescriptionCall in @(
    @{ Method = "Get"; Path = "/api/catalog/prescriptions/$uploadedPrescriptionId"; Headers = $customerHeaders; Label = "Fetched prescription by id" },
    @{ Method = "Get"; Path = "/api/catalog/prescriptions/my"; Headers = $customerHeaders; Label = "Fetched customer prescriptions" }
)) {
    try {
        $null = Invoke-Json -Method $prescriptionCall.Method -Path $prescriptionCall.Path -Headers $prescriptionCall.Headers
        Add-Result $prescriptionCall.Method.ToUpper() $prescriptionCall.Path $true "200" $prescriptionCall.Label
    } catch {
        Add-Result $prescriptionCall.Method.ToUpper() $prescriptionCall.Path $false "ERROR" $_.Exception.Message
    }
}

try {
    $null = Invoke-Json -Method "Delete" -Path "/api/orders/cart" -Headers $orderHeaders
} catch {
}

try {
    $null = Invoke-Json -Method "Get" -Path "/api/orders/cart" -Headers $orderHeaders
    Add-Result "GET" "/api/orders/cart" $true "200" "Fetched current cart"
} catch {
    Add-Result "GET" "/api/orders/cart" $false "ERROR" $_.Exception.Message
}

try {
    $cart = Invoke-Json -Method "Post" -Path "/api/orders/cart/items" -Headers $orderHeaders -Body @{
        medicineId = 1
        medicineName = "Paracetamol"
        price = 50.00
        quantity = 2
        requiresPrescription = $false
    }
    $cartItemId = $cart.items[0].id
    Add-Result "POST" "/api/orders/cart/items" $true "200" "Added medicine 1 to cart"
} catch {
    Add-Result "POST" "/api/orders/cart/items" $false "ERROR" $_.Exception.Message
}

if ($cartItemId) {
    try {
        $null = Invoke-Json -Method "Put" -Path "/api/orders/cart/items/${cartItemId}?quantity=3" -Headers $orderHeaders
        Add-Result "PUT" "/api/orders/cart/items/$cartItemId" $true "200" "Updated cart item quantity"
    } catch {
        Add-Result "PUT" "/api/orders/cart/items/$cartItemId" $false "ERROR" $_.Exception.Message
    }

    try {
        $null = Invoke-Json -Method "Delete" -Path "/api/orders/cart/items/$cartItemId" -Headers $orderHeaders
        Add-Result "DELETE" "/api/orders/cart/items/$cartItemId" $true "200" "Removed cart item"
    } catch {
        Add-Result "DELETE" "/api/orders/cart/items/$cartItemId" $false "ERROR" $_.Exception.Message
    }
}

try {
    $null = Invoke-Json -Method "Post" -Path "/api/orders/cart/items" -Headers $orderHeaders -Body @{
        medicineId = 2
        medicineName = "Amoxicillin"
        price = 120.50
        quantity = 1
        requiresPrescription = $true
    }
    Add-Result "POST" "/api/orders/cart/items" $true "200" "Added Rx medicine to cart"
} catch {
    Add-Result "POST" "/api/orders/cart/items" $false "ERROR" $_.Exception.Message
}

try {
    $address = Invoke-Json -Method "Post" -Path "/api/orders/addresses" -Headers $orderHeaders -Body @{
        fullName = "Customer Two"
        mobile = "8102418075"
        addressLine1 = "Main Road"
        addressLine2 = "Near Pharmacy"
        city = "Ara"
        state = "Bihar"
        pincode = "802301"
        default = $true
    }
    $addressId = $address.id
    Add-Result "POST" "/api/orders/addresses" $true "200" "Created address id $addressId"
} catch {
    Add-Result "POST" "/api/orders/addresses" $false "ERROR" $_.Exception.Message
}

try {
    $null = Invoke-Json -Method "Get" -Path "/api/orders/addresses" -Headers $orderHeaders
    Add-Result "GET" "/api/orders/addresses" $true "200" "Fetched addresses"
} catch {
    Add-Result "GET" "/api/orders/addresses" $false "ERROR" $_.Exception.Message
}

if ($addressId) {
    try {
        $order1 = Invoke-Json -Method "Post" -Path "/api/orders/checkout/start" -Headers $orderHeaders -Body @{
            addressId = $addressId
            prescriptionId = 102
            deliverySlot = "10AM-12PM"
        }
        $order1Id = $order1.id
        Add-Result "POST" "/api/orders/checkout/start" $true "200" "Created Rx order id $order1Id"
    } catch {
        Add-Result "POST" "/api/orders/checkout/start" $false "ERROR" $_.Exception.Message
    }
}

foreach ($orderReadCall in @(
    @{ Method = "Get"; Path = "/api/orders"; Headers = $orderHeaders; Label = "Fetched order list" }
)) {
    try {
        $null = Invoke-Json -Method $orderReadCall.Method -Path $orderReadCall.Path -Headers $orderReadCall.Headers
        Add-Result $orderReadCall.Method.ToUpper() $orderReadCall.Path $true "200" $orderReadCall.Label
    } catch {
        Add-Result $orderReadCall.Method.ToUpper() $orderReadCall.Path $false "ERROR" $_.Exception.Message
    }
}

if ($order1Id) {
    try {
        $null = Invoke-Json -Method "Get" -Path "/api/orders/$order1Id" -Headers $orderHeaders
        Add-Result "GET" "/api/orders/$order1Id" $true "200" "Fetched order by id"
    } catch {
        Add-Result "GET" "/api/orders/$order1Id" $false "ERROR" $_.Exception.Message
    }

    try {
        $null = Invoke-Json -Method "Put" -Path "/api/orders/$order1Id/status" -Headers $adminHeaders -Body @{
            status = "PRESCRIPTION_APPROVED"
        }
        Add-Result "PUT" "/api/orders/$order1Id/status" $true "200" "Approved prescription on order"
    } catch {
        Add-Result "PUT" "/api/orders/$order1Id/status" $false "ERROR" $_.Exception.Message
    }

    try {
        $null = Invoke-Json -Method "Post" -Path "/api/orders/$order1Id/payment" -Headers $orderHeaders -Body @{
            paymentMethod = "CARD"
            transactionReference = "TXN-$timestamp"
        }
        Add-Result "POST" "/api/orders/$order1Id/payment" $true "200" "Processed payment"
    } catch {
        Add-Result "POST" "/api/orders/$order1Id/payment" $false "ERROR" $_.Exception.Message
    }

    try {
        $null = Invoke-Json -Method "Put" -Path "/api/orders/$order1Id/status" -Headers $adminHeaders -Body @{
            status = "PACKED"
        }
        Add-Result "PUT" "/api/orders/$order1Id/status" $true "200" "Advanced paid order to packed"
    } catch {
        Add-Result "PUT" "/api/orders/$order1Id/status" $false "ERROR" $_.Exception.Message
    }
}

try {
    $null = Invoke-Json -Method "Post" -Path "/api/orders/cart/items" -Headers $orderHeaders -Body @{
        medicineId = 1
        medicineName = "Paracetamol"
        price = 50.00
        quantity = 1
        requiresPrescription = $false
    }
    $order2 = Invoke-Json -Method "Post" -Path "/api/orders/checkout/start" -Headers $orderHeaders -Body @{
        addressId = $addressId
        prescriptionId = $null
        deliverySlot = "2PM-4PM"
    }
    $order2Id = $order2.id
    Add-Result "POST" "/api/orders/checkout/start" $true "200" "Created non-Rx order id $order2Id"
} catch {
    Add-Result "POST" "/api/orders/checkout/start" $false "ERROR" $_.Exception.Message
}

if ($order2Id) {
    try {
        $null = Invoke-Json -Method "Post" -Path "/api/orders/$order2Id/cancel" -Headers $orderHeaders
        Add-Result "POST" "/api/orders/$order2Id/cancel" $true "200" "Cancelled second order"
    } catch {
        Add-Result "POST" "/api/orders/$order2Id/cancel" $false "ERROR" $_.Exception.Message
    }
}

try {
    $null = Invoke-Json -Method "Post" -Path "/api/orders/cart/items" -Headers $orderHeaders -Body @{
        medicineId = 4
        medicineName = "Cough Syrup"
        price = 95.75
        quantity = 1
        requiresPrescription = $false
    }
    $null = Invoke-Json -Method "Delete" -Path "/api/orders/cart" -Headers $orderHeaders
    Add-Result "DELETE" "/api/orders/cart" $true "200" "Cleared cart"
} catch {
    Add-Result "DELETE" "/api/orders/cart" $false "ERROR" $_.Exception.Message
}

foreach ($adminCall in @(
    @{ Method = "Get"; Path = "/api/admin/dashboard"; Headers = $adminHeaders; Label = "Dashboard fetched" },
    @{ Method = "Get"; Path = "/api/admin/reports/sales"; Headers = $adminHeaders; Label = "Sales report fetched" },
    @{ Method = "Get"; Path = "/api/admin/reports/inventory"; Headers = $adminHeaders; Label = "Inventory report fetched" },
    @{ Method = "Get"; Path = "/api/admin/orders"; Headers = $adminHeaders; Label = "Admin order list fetched" }
)) {
    try {
        $null = Invoke-Json -Method $adminCall.Method -Path $adminCall.Path -Headers $adminCall.Headers
        Add-Result $adminCall.Method.ToUpper() $adminCall.Path $true "200" $adminCall.Label
    } catch {
        Add-Result $adminCall.Method.ToUpper() $adminCall.Path $false "ERROR" $_.Exception.Message
    }
}

if ($order1Id) {
    try {
        $null = Invoke-Json -Method "Put" -Path "/api/admin/orders/$order1Id/status" -Headers $adminHeaders -Body @{
            status = "OUT_FOR_DELIVERY"
        }
        Add-Result "PUT" "/api/admin/orders/$order1Id/status" $true "200" "Admin order status updated"
    } catch {
        Add-Result "PUT" "/api/admin/orders/$order1Id/status" $false "ERROR" $_.Exception.Message
    }
}

$passCount = ($results | Where-Object { $_.Success }).Count
$failCount = ($results | Where-Object { -not $_.Success }).Count

$lines = @()
$lines += "# Pharmacy Endpoint Report"
$lines += ""
$lines += "Date: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
$lines += ""
$lines += "## Summary"
$lines += ""
$lines += "- Passed: $passCount"
$lines += "- Failed: $failCount"
$lines += ""
$lines += "## Results"
$lines += ""
$lines += "| Method | Path | Result | Status | Details |"
$lines += "| --- | --- | --- | --- | --- |"

foreach ($result in $results) {
    $resultText = if ($result.Success) { "PASS" } else { "FAIL" }
    $safeDetails = ($result.Details -replace "\|", "/") -replace "\r?\n", " "
    $lines += "| $($result.Method) | $($result.Path) | $resultText | $($result.Status) | $safeDetails |"
}

[System.IO.File]::WriteAllLines((Resolve-Path $reportPath), $lines)

$results | ConvertTo-Json -Depth 5
