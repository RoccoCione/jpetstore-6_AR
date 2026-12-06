<%--

       Copyright 2010-2026 the original author or authors.

       Licensed under the Apache License, Version 2.0 (the "License");
       you may not use this file except in compliance with the License.
       You may obtain a copy of the License at

          https://www.apache.org/licenses/LICENSE-2.0

       Unless required by applicable law or agreed to in writing, software
       distributed under the License is distributed on an "AS IS" BASIS,
       WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
       See the License for the specific language governing permissions and
       limitations under the License.

--%>
<%@ include file="../common/IncludeTop.jsp"%>

<div id="BackLink"><a href="${pageContext.request.contextPath}/cart">Return to Shopping Cart</a></div>

<div id="Catalog">

    <h2>Checkout Summary</h2>

    <table>

        <tr>
            <th>Item ID</th>
            <th>Product ID</th>
            <th>Description</th>
            <th>In Stock?</th>
            <th>Quantity</th>
            <th>List Price</th>
            <th>Total Cost</th>
        </tr>

        <c:forEach var="cartItem" items="${cart.cartItemList}">
            <tr>
                <td><a href="${pageContext.request.contextPath}/catalog/viewItem?itemId=${cartItem.item.itemId}">${cartItem.item.itemId}</a></td>
                <td>${cartItem.item.product.productId}</td>
                <td>${cartItem.item.attribute1} ${cartItem.item.attribute2} ${cartItem.item.attribute3} ${cartItem.item.attribute4}
                    ${cartItem.item.attribute5} ${cartItem.item.product.name}</td>
                <td>${cartItem.inStock}</td>
                <td>${cartItem.quantity}</td>
                <td><fmt:formatNumber value="${cartItem.item.listPrice}" pattern="$#,##0.00" /></td>
                <td><fmt:formatNumber value="${cartItem.total}" pattern="$#,##0.00" /></td>
            </tr>
        </c:forEach>
        <tr>
            <td colspan="7">Sub Total: <fmt:formatNumber value="${cart.subTotal}" pattern="$#,##0.00" /></td>
        </tr>
    </table>

</div>

<%@ include file="../common/IncludeBottom.jsp"%>
