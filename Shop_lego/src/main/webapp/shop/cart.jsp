<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
  String root = request.getContextPath();
  @SuppressWarnings("unchecked")
  List<Map<String,Object>> cart = (List<Map<String,Object>>) session.getAttribute("cartList");
  if (cart == null) cart = new ArrayList<>();
  int sum = 0; for (Map<String,Object> p : cart) { sum += ((Integer)p.get("price")).intValue() * ((Integer)p.get("quantity")).intValue(); }
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>장바구니</title>
  <jsp:include page="/layout/meta.jsp" />
  <jsp:include page="/layout/link.jsp" />
</head>
<body>
<%@ include file="/layout/header.jsp" %>
<%@ include file="/layout/csrf.jspf" %>
<%@ include file="/layout/toast.jspf" %>

<div class="container py-4">
  <h2 class="mb-3">
    <span class="material-icons align-text-bottom me-1">shopping_bag</span>
    장바구니
  </h2>
  <table class="table table-striped table-hover table-bordered text-center align-middle">
    <thead>
      <tr class="table-primary">
        <th>이미지</th><th>상품</th><th>가격</th><th style="width:160px">수량</th><th>소계</th><th>비고</th>
      </tr>
    </thead>
    <tbody>
      <% if (cart.isEmpty()) { %>
      <tr><td colspan="6">추가된 상품이 없습니다.</td></tr>
  <% } else { for (Map<String,Object> p : cart) { int price = ((Integer)p.get("price")).intValue(); int total = price * ((Integer)p.get("quantity")).intValue(); %>
      <tr>
  <td><img src="<%= root %>/static/img/legoimg/<%= (String)p.get("img") %>" alt="" style="width:80px;height:80px;object-fit:cover" onerror="this.src='<%= root %>/static/img/no-image.jpg'"/></td>
  <td class="text-start"><%= (String)p.get("name") %></td>
        <td><%= String.format("%,d원", price) %></td>
        <td>
          <form class="d-flex" action="<%= root %>/shop/cart_action.jsp" method="post" onsubmit="return (this.qty.value>0)">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="id" value="<%= (String)p.get("id") %>">
            <input type="hidden" name="_csrf" value="<%= csrf %>">
            <input type="number" name="qty" class="form-control me-2" value="<%= ((Integer)p.get("quantity")).intValue() %>" min="1">
            <button class="btn btn-outline-secondary">변경</button>
          </form>
        </td>
        <td><%= String.format("%,d원", total) %></td>
        <td>
          <form action="<%= root %>/shop/cart_action.jsp" method="post">
            <input type="hidden" name="action" value="remove">
            <input type="hidden" name="id" value="<%= (String)p.get("id") %>">
            <input type="hidden" name="_csrf" value="<%= csrf %>">
            <button class="btn btn-outline-danger btn-sm">삭제</button>
          </form>
        </td>
      </tr>
      <% } } %>
    </tbody>
    <tfoot>
      <% if (!cart.isEmpty()) { %>
      <tr>
        <td colspan="4" class="text-end">총액</td>
        <td colspan="2" class="fw-bold"><%= String.format("%,d원", sum) %></td>
      </tr>
      <% } %>
    </tfoot>
  </table>

  <div class="d-flex gap-2">
    <a href="<%= root %>/shop/products.jsp" class="btn btn-outline-secondary">쇼핑 계속</a>
    <a href="<%= root %>/shop/checkout.jsp" class="btn btn-primary <%= cart.isEmpty()?"disabled":"" %>">제품 구매</a>
    <form action="<%= root %>/shop/cart_action.jsp" method="post" class="ms-auto">
      <input type="hidden" name="action" value="clear">
      <input type="hidden" name="_csrf" value="<%= csrf %>">
      <button class="btn btn-outline-danger <%= cart.isEmpty()?"disabled":"" %>">장바구니 비우기</button>
    </form>
  </div>
</div>

<jsp:include page="/layout/footer.jsp" />
<jsp:include page="/layout/script.jsp" />
</body>
</html>
