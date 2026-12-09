package com.agrilink.order;
import org.springframework.data.jpa.repository.*; import org.springframework.data.repository.query.Param; import java.util.*;
public interface OrderRepository extends JpaRepository<Order,UUID> { List<Order> findByBuyerIdOrFarmerId(UUID buyerId,UUID farmerId); }
