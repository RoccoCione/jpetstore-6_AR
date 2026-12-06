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
<h3>Account Information</h3>

<table>
    <tr>
        <th scope="row"><label for="firstName">First name:</label></th>
        <td><input id="firstName" type="text" name="firstName" value="${account.firstName}" /></td>
    </tr>
    <tr>
        <th scope="row"><label for="lastName">Last name:</label></th>
        <td><input id="lastName" type="text" name="lastName" value="${account.lastName}" /></td>
    </tr>
    <tr>
        <th scope="row"><label for="email">Email:</label></th>
        <td><input id="email" type="text" size="40" name="email" value="${account.email}" /></td>
    </tr>
    <tr>
        <th scope="row"><label for="phone">Phone:</label></th>
        <td><input id="phone" type="text" name="phone" value="${account.phone}" /></td>
    </tr>
    <tr>
        <th scope="row"><label for="address1">Address 1:</label></th>
        <td><input id="address1" type="text" size="40" name="address1" value="${account.address1}" /></td>
    </tr>
    <tr>
        <th scope="row"><label for="address2">Address 2:</label></th>
        <td><input id="address2" type="text" size="40" name="address2" value="${account.address2}" /></td>
    </tr>
    <tr>
        <th scope="row"><label for="city">City:</label></th>
        <td><input id="city" type="text" name="city" value="${account.city}" /></td>
    </tr>
    <tr>
        <th scope="row"><label for="state">State:</label></th>
        <td><input id="state" type="text" size="4" name="state" value="${account.state}" /></td>
    </tr>
    <tr>
        <th scope="row"><label for="zip">Zip:</label></th>
        <td><input id="zip" type="text" size="10" name="zip" value="${account.zip}" /></td>
    </tr>
    <tr>
        <th scope="row"><label for="country">Country:</label></th>
        <td><input id="country" type="text" size="15" name="country" value="${account.country}" /></td>
    </tr>
</table>

<h3>Profile Information</h3>

<table>
    <tr>
        <th scope="row"><label for="languagePreference">Language Preference:</label></th>
        <td>
            <select id="languagePreference" name="languagePreference">
                <c:forEach var="lang" items="${languages}">
                    <option value="${lang}" <c:if test="${account.languagePreference == lang}">selected</c:if>>${lang}</option>
                </c:forEach>
            </select>
        </td>
    </tr>
    <tr>
        <th scope="row"><label for="favouriteCategoryId">Favourite Category:</label></th>
        <td>
            <select id="favouriteCategoryId" name="favouriteCategoryId">
                <c:forEach var="cat" items="${categories}">
                    <option value="${cat}" <c:if test="${account.favouriteCategoryId == cat}">selected</c:if>>${cat}</option>
                </c:forEach>
            </select>
        </td>
    </tr>
    <tr>
        <th scope="row"><label for="listOption">Enable MyList</label></th>
        <td><input id="listOption" type="checkbox" name="listOption" value="true" <c:if test="${account.listOption}">checked</c:if> /></td>
    </tr>
    <tr>
        <th scope="row"><label for="bannerOption">Enable MyBanner</label></th>
        <td><input id="bannerOption" type="checkbox" name="bannerOption" value="true" <c:if test="${account.bannerOption}">checked</c:if> /></td>
    </tr>

</table>
