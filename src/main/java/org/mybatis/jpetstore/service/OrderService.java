/*
 *    Copyright 2010-2026 the original author or authors.
 *
 *    Licensed under the Apache License, Version 2.0 (the "License");
 *    you may not use this file except in compliance with the License.
 *    You may obtain a copy of the License at
 *
 *       https://www.apache.org/licenses/LICENSE-2.0
 *
 *    Unless required by applicable law or agreed to in writing, software
 *    distributed under the License is distributed on an "AS IS" BASIS,
 *    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *    See the License for the specific language governing permissions and
 *    limitations under the License.
 */
package org.mybatis.jpetstore.service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.jpetstore.domain.LineItem;
import org.mybatis.jpetstore.domain.Order;
import org.mybatis.jpetstore.domain.Sequence;
import org.mybatis.jpetstore.mapper.ItemMapper;
import org.mybatis.jpetstore.mapper.LineItemMapper;
import org.mybatis.jpetstore.mapper.OrderMapper;
import org.mybatis.jpetstore.mapper.SequenceMapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * The Class OrderService.
 */
@Service
public class OrderService {

  /** The item mapper. */
  private final ItemMapper itemMapper;
  /** The order mapper. */
  private final OrderMapper orderMapper;
  /** The sequence mapper. */
  private final SequenceMapper sequenceMapper;
  /** The line item mapper. */
  private final LineItemMapper lineItemMapper;

  /**
   * Instantiates a new order service.
   *
   * @param itemMapper
   *          the item mapper
   * @param orderMapper
   *          the order mapper
   * @param sequenceMapper
   *          the sequence mapper
   * @param lineItemMapper
   *          the line item mapper
   */
  public OrderService(final ItemMapper itemMapper, final OrderMapper orderMapper, final SequenceMapper sequenceMapper,
      final LineItemMapper lineItemMapper) {
    this.itemMapper = itemMapper;
    this.orderMapper = orderMapper;
    this.sequenceMapper = sequenceMapper;
    this.lineItemMapper = lineItemMapper;
  }

  /**
   * Insert order.
   *
   * @param order
   *          the order
   */
  @Transactional
  public void insertOrder(final Order order) {
    order.setOrderId(getNextId("ordernum"));
    for (final LineItem lineItem : order.getLineItems()) {
      final Map<String, Object> param = new HashMap<>(2);
      param.put("itemId", lineItem.getItemId());
      param.put("increment", lineItem.getQuantity());
      itemMapper.updateInventoryQuantity(param);
    }

    orderMapper.insertOrder(order);
    orderMapper.insertOrderStatus(order);
    for (final LineItem lineItem : order.getLineItems()) {
      lineItem.setOrderId(order.getOrderId());
      lineItemMapper.insertLineItem(lineItem);
    }
  }

  /**
   * Gets the order.
   *
   * @param orderId
   *          the order id
   *
   * @return the order
   */
  @Transactional
  public Order getOrder(final int orderId) {
    final Order order = orderMapper.getOrder(orderId);
    order.setLineItems(lineItemMapper.getLineItemsByOrderId(orderId));

    // getItem already reads the inventory quantity (QTY) with a join, so no second query per line item is needed
    for (final LineItem lineItem : order.getLineItems()) {
      lineItem.setItem(itemMapper.getItem(lineItem.getItemId()));
    }

    return order;
  }

  /**
   * Gets the orders by username.
   *
   * @param username
   *          the username
   *
   * @return the orders by username
   */
  public List<Order> getOrdersByUsername(final String username) {
    return orderMapper.getOrdersByUsername(username);
  }

  /**
   * Gets the next id.
   *
   * @param name
   *          the name
   *
   * @return the next id
   */
  public int getNextId(final String name) {
    final Sequence sequence = sequenceMapper.getSequence(new Sequence(name, -1));
    if (sequence == null) {
      throw new IllegalArgumentException(
          "Error: A null sequence was returned from the database (could not get next " + name + " sequence).");
    }
    final Sequence parameterObject = new Sequence(name, sequence.getNextId() + 1);
    sequenceMapper.updateSequence(parameterObject);
    return sequence.getNextId();
  }

}
