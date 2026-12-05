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
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.TimeUnit;

import org.apache.ibatis.cache.Cache;
import org.apache.ibatis.cache.decorators.SerializedCache;
import org.apache.ibatis.cache.impl.PerpetualCache;
import org.mybatis.jpetstore.domain.Item;
import org.mybatis.jpetstore.domain.Product;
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

/**
 * Costo di un "cache hit" della cache di secondo livello di MyBatis per una lista di Item del catalogo (come
 * getItemListByProduct).
 * <ul>
 * <li>readWrite: comportamento di default di &lt;cache /&gt;, ogni hit deserializza una copia (SerializedCache)</li>
 * <li>readOnly: &lt;cache readOnly="true" /&gt;, ogni hit restituisce l'istanza gia' in cache</li>
 * </ul>
 * Il benchmark contiene entrambe le configurazioni, quindi da' lo stesso risultato su baseline e tech-sustainability:
 * serve a stimare il guadagno per richiesta della modifica ai mapper del catalogo.
 */
@BenchmarkMode(Mode.AverageTime)
@OutputTimeUnit(TimeUnit.MICROSECONDS)
@Warmup(iterations = 5, time = 1)
@Measurement(iterations = 10, time = 1)
@Fork(2)
@State(Scope.Thread)
public class CacheHitBenchmark {

  private static final String KEY = "getItemListByProduct:FI-SW-01";

  /** Numero di Item restituiti dalla query (nel catalogo di JPetStore un prodotto ha 1-5 item). */
  @Param({ "1", "5", "20" })
  int items;

  private Cache readWrite;
  private Cache readOnly;

  @Setup(Level.Trial)
  public void setUp() {
    final List<Item> list = new ArrayList<>();
    for (int i = 0; i < items; i++) {
      final Product product = new Product();
      product.setProductId("FI-SW-01");
      product.setCategoryId("FISH");
      product.setName("Angelfish");
      product.setDescription("<image src=\"../images/fish1.gif\">Salt Water fish from Australia");
      final Item item = new Item();
      item.setItemId("EST-" + i);
      item.setProduct(product);
      item.setListPrice(new BigDecimal("16.50"));
      item.setUnitCost(new BigDecimal("10.00"));
      item.setSupplierId(1);
      item.setStatus("P");
      item.setAttribute1("Large");
      item.setQuantity(10000);
      list.add(item);
    }
    readWrite = new SerializedCache(new PerpetualCache("readWrite"));
    readWrite.putObject(KEY, list);
    readOnly = new PerpetualCache("readOnly");
    readOnly.putObject(KEY, list);
  }

  @Benchmark
  public Object readWriteHit() {
    return readWrite.getObject(KEY);
  }

  @Benchmark
  public Object readOnlyHit() {
    return readOnly.getObject(KEY);
  }
}
