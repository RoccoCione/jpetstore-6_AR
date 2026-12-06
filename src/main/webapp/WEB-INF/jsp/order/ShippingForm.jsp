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
        <input type="hidden" name="confirmed" value="false" />

        <table>
            <tr>
                <th colspan=2>Shipping Address</th>
            </tr>

            <tr>
                <th scope="row"><label for="shipToFirstName">First name:</label></th>
                <td><input id="shipToFirstName" type="text" name="shipToFirstName" value="${order.shipToFirstName}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="shipToLastName">Last name:</label></th>
                <td><input id="shipToLastName" type="text" name="shipToLastName" value="${order.shipToLastName}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="shipAddress1">Address 1:</label></th>
                <td><input id="shipAddress1" type="text" size="40" name="shipAddress1" value="${order.shipAddress1}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="shipAddress2">Address 2:</label></th>
                <td><input id="shipAddress2" type="text" size="40" name="shipAddress2" value="${order.shipAddress2}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="shipCity">City:</label></th>
                <td><input id="shipCity" type="text" name="shipCity" value="${order.shipCity}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="shipState">State:</label></th>
                <td><input id="shipState" type="text" size="4" name="shipState" value="${order.shipState}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="shipZip">Zip:</label></th>
                <td><input id="shipZip" type="text" size="10" name="shipZip" value="${order.shipZip}" /></td>
            </tr>
            <tr>
                <th scope="row"><label for="shipCountry">Country:</label></th>
                <td><input id="shipCountry" type="text" size="15" name="shipCountry" value="${order.shipCountry}" /></td>
            </tr>

        </table>

        <input type="submit" name="newOrder" value="Continue" />

    </form>
</div>

<%@ include file="../common/IncludeBottom.jsp"%>
