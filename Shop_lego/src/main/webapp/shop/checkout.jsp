<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%@ include file="/layout/csrf.jspf" %>
<%
    String root = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Map<String,Object>> cart = (List<Map<String,Object>>) session.getAttribute("cartList");
    if (cart == null) cart = new ArrayList<>();
    int sum = 0; 
    for (Map<String,Object> p : cart) { 
        Integer price = (Integer)p.get("price");
        Integer quantity = (Integer)p.get("quantity");
        if (price != null && quantity != null) {
            sum += price.intValue() * quantity.intValue(); 
        }
    }

  String op = request.getParameter("op");
    if ("remove".equals(op)) {
        String id = request.getParameter("id");
        for (java.util.Iterator<Map<String,Object>> it = cart.iterator(); it.hasNext();) {
            Map<String,Object> p = it.next();
            if (id.equals((String)p.get("id"))) {
                it.remove();
                break;
            }
        }
        session.setAttribute("cartList", cart);
        response.sendRedirect(root + "/shop/checkout.jsp");
        return;
    }
    if ("cancel".equals(op)) {
        response.sendRedirect(root + "/shop/cart.jsp");
        return;
    }
  if ("pay".equals(op)) {
    // CSRF validation
    String paymentCsrf = request.getParameter("_csrf");
    String csrfSession = (String)session.getAttribute("_csrf_token");
    if (csrfSession == null || paymentCsrf == null || !csrfSession.equals(paymentCsrf)) {
      session.setAttribute("_toast", "잘못된 요청입니다. (CSRF)");
      session.setAttribute("_toast_type", "오류");
      response.sendRedirect(root + "/shop/checkout.jsp");
      return;
    }
    if (cart.isEmpty()) {
      session.setAttribute("_toast", "결제할 상품이 없습니다.");
      session.setAttribute("_toast_type", "오류");
      response.sendRedirect(root + "/shop/checkout.jsp");
      return;
    }
    // 결제 처리
    int orderNo = (int)(System.currentTimeMillis() / 1000);
    session.setAttribute("cartList", new ArrayList<Map<String,Object>>());
    session.setAttribute("_toast", "결제가 완료되었습니다. 주문번호: " + orderNo);
    session.setAttribute("_toast_type", "성공");
    response.sendRedirect(root + "/shop/products.jsp");
    return;
  }
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>LEGO Checkout</title>
  <jsp:include page="/layout/meta.jsp" />
  <jsp:include page="/layout/link.jsp" />
</head>
<body>
<%@ include file="/layout/header.jsp" %>
<%@ include file="/layout/toast.jspf" %>

<div class="container py-4">
  <h2 class="mb-3">결제</h2>
  <% if (cart.isEmpty()) { %>
    <div class="alert alert-info">결제할 상품이 없습니다.</div>
  <% } else { %>
  <table class="table table-striped table-hover table-bordered text-center align-middle">
    <thead>
      <tr class="table-primary"><th>상품</th><th>가격</th><th>수량</th><th>소계</th><th>비고</th></tr>
    </thead>
    <tbody>
      <% for (Map<String,Object> p : cart) { 
         Integer priceObj = (Integer)p.get("price");
         Integer quantityObj = (Integer)p.get("quantity");
         int price = priceObj == null ? 0 : priceObj.intValue();
         int quantity = quantityObj == null ? 0 : quantityObj.intValue();
         int total = price * quantity; %>
      <tr>
        <td class="text-start"><%= (String)p.get("name") %></td>
        <td><%= String.format("%,d원", price) %></td>
        <td><%= quantity %></td>
        <td><%= String.format("%,d원", total) %></td>
        <td><a class="btn btn-outline-danger btn-sm" href="<%= root %>/shop/checkout.jsp?op=remove&id=<%= (String)p.get("id") %>">삭제</a></td>
      </tr>
      <% } %>
    </tbody>
    <tfoot>
      <tr><td colspan="3" class="text-end">총액</td><td colspan="2" class="fw-bold"><%= String.format("%,d원", sum) %></td></tr>
    </tfoot>
  </table>
  <div class="d-flex gap-2">
    <a href="<%= root %>/shop/checkout.jsp?op=cancel" class="btn btn-outline-secondary">결제취소</a>
    <form action="<%= root %>/shop/checkout.jsp" method="post" class="m-0">
      <input type="hidden" name="op" value="pay">
      <input type="hidden" name="_csrf" value="<%= csrf %>">
      <button class="btn btn-primary" <%= cart.isEmpty()?"disabled":"" %>>결제 처리</button>
    </form>
  </div>
  <% } %>
</div>

<jsp:include page="/layout/footer.jsp" />
<jsp:include page="/layout/script.jsp" />
</body>
</html>
