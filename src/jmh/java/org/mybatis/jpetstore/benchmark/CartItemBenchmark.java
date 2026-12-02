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

import org.mybatis.jpetstore.domain.CartItem;
import org.mybatis.jpetstore.domain.Item;
import org.openjdk.jmh.annotations.Benchmark;
import org.openjdk.jmh.annotations.BenchmarkMode;
import org.openjdk.jmh.annotations.Fork;
import org.openjdk.jmh.annotations.Level;
import org.openjdk.jmh.annotations.Measurement;
import org.openjdk.jmh.annotations.Mode;
import org.openjdk.jmh.annotations.OutputTimeUnit;
import org.openjdk.jmh.annotations.Scope;
import org.openjdk.jmh.annotations.Setup;
import org.openjdk.jmh.annotations.State;
import org.openjdk.jmh.annotations.Warmup;

@BenchmarkMode(Mode.AverageTime)
@OutputTimeUnit(TimeUnit.NANOSECONDS)
@Warmup(iterations = 5, time = 1)
@Measurement(iterations = 10, time = 1)
@Fork(2)
@State(Scope.Thread)
public class CartItemBenchmark {

  private CartItem cartItem;

  @Setup(Level.Iteration)
  public void setUp() {
    Item item = new Item();
    item.setItemId("EST-1");
    item.setListPrice(new BigDecimal("16.50"));
    cartItem = new CartItem();
    cartItem.setItem(item);
    cartItem.setQuantity(1);
  }

  @Benchmark
  public BigDecimal incrementQuantity() {
    cartItem.incrementQuantity();
    return cartItem.getTotal();
  }

  @Benchmark
  public BigDecimal setQuantity() {
    cartItem.setQuantity(3);
    return cartItem.getTotal();
  }
}
