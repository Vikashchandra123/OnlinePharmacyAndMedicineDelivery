package com.pharmacy.admin.service;

import com.pharmacy.admin.dto.OrderStatusRequest;
import com.pharmacy.admin.dto.OrderSummaryDTO;
import com.pharmacy.admin.enums.OrderStatus;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

@Service
public class AdminOrderService {

    @Value("${order.datasource.url}")
    private String orderDbUrl;

    @Value("${order.datasource.username}")
    private String orderDbUsername;

    @Value("${order.datasource.password}")
    private String orderDbPassword;

    public List<OrderSummaryDTO> getAllOrders() {
        List<OrderSummaryDTO> orders = new ArrayList<>();
        String sql = "SELECT id, user_email, status, total_amount, " +
                     "created_at FROM orders ORDER BY created_at DESC";

        try {
            Connection conn = DriverManager.getConnection(
                orderDbUrl, orderDbUsername, orderDbPassword);
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                OrderSummaryDTO o = new OrderSummaryDTO();
                o.setId(rs.getLong("id"));
                o.setUserEmail(rs.getString("user_email"));
                o.setStatus(OrderStatus.valueOf(rs.getString("status")));
                o.setTotalAmount(rs.getBigDecimal("total_amount"));
                o.setCreatedAt(rs.getTimestamp("created_at")
                    .toLocalDateTime());
                orders.add(o);
            }
            conn.close();
        } catch (Exception e) {
            throw new RuntimeException("Error fetching orders: "
                + e.getMessage());
        }
        return orders;
    }

    public OrderSummaryDTO updateOrderStatus(Long orderId,
                                              OrderStatusRequest request) {
        String updateSql = "UPDATE orders SET status = ? WHERE id = ?";
        String selectSql = "SELECT id, user_email, status, " +
                           "total_amount, created_at FROM orders WHERE id = ?";

        try {
            Connection conn = DriverManager.getConnection(
                orderDbUrl, orderDbUsername, orderDbPassword);

            // Update status
            PreparedStatement updatePs = conn.prepareStatement(updateSql);
            updatePs.setString(1, request.getStatus().name());
            updatePs.setLong(2, orderId);
            updatePs.executeUpdate();

            // Fetch updated order
            PreparedStatement selectPs = conn.prepareStatement(selectSql);
            selectPs.setLong(1, orderId);
            ResultSet rs = selectPs.executeQuery();

            if (rs.next()) {
                OrderSummaryDTO o = new OrderSummaryDTO();
                o.setId(rs.getLong("id"));
                o.setUserEmail(rs.getString("user_email"));
                o.setStatus(OrderStatus.valueOf(rs.getString("status")));
                o.setTotalAmount(rs.getBigDecimal("total_amount"));
                o.setCreatedAt(rs.getTimestamp("created_at")
                    .toLocalDateTime());
                conn.close();
                return o;
            }
            conn.close();
            throw new RuntimeException("Order not found: " + orderId);

        } catch (RuntimeException e) {
            throw e;
        } catch (Exception e) {
            throw new RuntimeException("Error updating order: "
                + e.getMessage());
        }
    }
}