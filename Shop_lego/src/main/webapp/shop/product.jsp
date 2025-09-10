<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="shop.dao.ProductRepository,shop.dto.Product" %>
<%
    request.setCharacterEncoding("UTF-8");
    String root = request.getContextPath();
    String id = request.getParameter("id");
    ProductRepository repo = new ProductRepository();
    Product p = (id == null) ? null : repo.getProductById(id);
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title><%= p == null ? "상품 없음" : p.getName() %> - LEGO</title>
  <jsp:include page="/layout/meta.jsp" />
  <jsp:include page="/layout/link.jsp" />
  <style>
    .detail-img { width:100%; height:360px; object-fit:cover; }
  </style>
</head>
<body>
  <%@ include file="/layout/header.jsp" %>
<%@ include file="/layout/csrf.jspf" %>

<div class="container py-4">
  <% if (p == null) { %>
    <div class="alert alert-warning">상품을 찾을 수 없습니다.</div>
  <% } else { %>
  <div class="row g-4">
    <div class="col-12 col-md-6">
      <div class="card">
        <img class="detail-img" src="<%= root %>/shop/img?id=<%= p.getProductId() %>" alt="<%= p.getName() %>">
      </div>
    </div>
    <div class="col-12 col-md-6">
      <h2 class="mb-2"><%= p.getName() %></h2>
      <div class="text-muted mb-2"><%= p.getCategory() == null ? "LEGO" : p.getCategory() %></div>
      <div class="fs-3 fw-bold mb-3"><%= p.getUnitPrice() == null ? "-" : String.format("%,d원", p.getUnitPrice()) %></div>
      <p class="mb-4"><%= p.getDescription() == null ? "" : p.getDescription() %></p>
      <form class="d-flex gap-2" action="<%= root %>/shop/cart_action.jsp" method="post" onsubmit="return (this.qty.value>0)">
        <input type="hidden" name="action" value="add">
        <input type="hidden" name="id" value="<%= p.getProductId() %>">
        <input type="hidden" name="_csrf" value="<%= csrf %>">
        <input type="number" name="qty" class="form-control" value="1" min="1" style="max-width:120px;">
        <button type="submit" class="btn btn-outline-primary">장바구니</button>
        <button type="submit" name="direct" value="checkout" class="btn btn-primary">바로구매</button>
      </form>
    </div>
  </div>
  <% } %>
</div>

<jsp:include page="/layout/footer.jsp" />
<jsp:include page="/layout/script.jsp" />
</body>
</html>
