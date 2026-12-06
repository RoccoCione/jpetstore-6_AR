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

<div id="Catalog">
    <form method="post" action="${pageContext.request.contextPath}/order/new">

        <table>
            <tr>
                <th colspan=2>Payment Details</th>
            </tr>
            <tr>
                <th scope="row"><label for="cardType">Card Type:</label></th>
                <td>
                    <select id="cardType" name="cardType">
                        <c:forEach var="type" items="${creditCardTypes}">
                            <option value="${type}">${type}</option>
                    </c:forEach>
                    </select>
                </td>
            </tr>
            <tr>
                <th scope="row"><label for="creditCard">Card Number:</label></th>
                <td><input id="creditCard" type="text" name="creditCard" value="${order.creditCard}" /> * Use a fake number!</td>
            </tr>
            <tr>
                <th scope="row"><label for="expiryDate">Expiry Date (MM/YYYY):</label></th>
                <td><input id="expiryDate" type="text" name="expiryDate" value="${order.expiryDate}" /></td>
            </tr>
            <tr>
                <th colspan=2>Billing Address</th>
            </tr>

            <tr>
                <th scope="row"><label for="billToFirstName">First name:</label></th>
                <td><input id="billToFirstName" type="text" name="billToFirstName" value="${order.billToFirstName}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="billToLastName">Last name:</label></th>
                <td><input id="billToLastName" type="text" name="billToLastName" value="${order.billToLastName}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="billAddress1">Address 1:</label></th>
                <td><input id="billAddress1" type="text" size="40" name="billAddress1" value="${order.billAddress1}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="billAddress2">Address 2:</label></th>
                <td><input id="billAddress2" type="text" size="40" name="billAddress2" value="${order.billAddress2}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="billCity">City:</label></th>
                <td><input id="billCity" type="text" name="billCity" value="${order.billCity}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="billState">State:</label></th>
                <td><input id="billState" type="text" size="4" name="billState" value="${order.billState}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="billZip">Zip:</label></th>
                <td><input id="billZip" type="text" size="10" name="billZip" value="${order.billZip}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="billCountry">Country:</label></th>
                <td><input id="billCountry" type="text" size="15" name="billCountry" value="${order.billCountry}" /></td>
            </tr>

            <tr>
                <td colspan=2>
                    <input id="shippingAddressRequired" type="checkbox" name="shippingAddressRequired" value="true" />
                    <label for="shippingAddressRequired">Ship to different address...</label>
                </td>
            </tr>

        </table>

        <input type="submit" name="newOrder" value="Continue" />

    </form>
</div>

<%@ include file="../common/IncludeBottom.jsp"%>
