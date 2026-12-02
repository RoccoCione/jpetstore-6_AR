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
package org.mybatis.jpetstore.benchmark;

import java.math.BigDecimal;
import java.util.concurrent.TimeUnit;

import org.mybatis.jpetstore.domain.Account;
import org.mybatis.jpetstore.domain.Cart;
import org.mybatis.jpetstore.domain.Item;
import org.mybatis.jpetstore.domain.Order;
import org.openjdk.jmh.annotations.Benchmark;
import org.openjdk.jmh.annotations.BenchmarkMode;
import org.openjdk.jmh.annotations.Fork;
import org.openjdk.jmh.annotations.Level;
import org.openjdk.jmh.annotations.Measurement;
import org.openjdk.jmh.annotations.Mode;
import org.openjdk.jmh.annotations.OutputTimeUnit;
import org.openjdk.jmh.annotations.Param;
import org.openjdk.jmh.annotations.Scope;
import org.openjdk.jmh.annotations.Setup;
import org.openjdk.jmh.annotations.State;
import org.openjdk.jmh.annotations.Warmup;

@BenchmarkMode(Mode.AverageTime)
@OutputTimeUnit(TimeUnit.MICROSECONDS)
@Warmup(iterations = 5, time = 1)
@Measurement(iterations = 10, time = 1)
@Fork(2)
@State(Scope.Thread)
public class OrderBenchmark {

  @Param({ "1", "10", "100" })
  int items;

  private Account account;
  private Cart cart;

  @Setup(Level.Trial)
  public void setUp() {
    account = new Account();
    account.setUsername("j2ee");
    account.setFirstName("ABC");
    account.setLastName("XYX");
    account.setAddress1("901 San Antonio Road");
    account.setAddress2("MS UCUP02-206");
    account.setCity("Palo Alto");
    account.setState("CA");
    account.setZip("94303");
    account.setCountry("USA");

    cart = new Cart();
    for (int i = 0; i < items; i++) {
      Item item = new Item();
      item.setItemId("EST-" + i);
      item.setListPrice(new BigDecimal("16.50"));
      cart.addItem(item, true);
    }
  }

  /** Crea un nuovo ordine ad ogni chiamata (la lista delle righe non cresce tra una chiamata e l'altra). */
  @Benchmark
  public Order initOrder() {
    Order order = new Order();
    order.initOrder(account, cart);
    return order;
  }
}
