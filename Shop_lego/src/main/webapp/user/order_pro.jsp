<%@page import="shop.dto.Product"%>
<%@page import="java.util.List"%>
<%@page import="shop.dao.OrderRepository"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");
	String root = request.getContextPath();
	String phone = request.getParameter("phone");
	String orderPw = request.getParameter("orderPw");
	String csrf = request.getParameter("_csrf");
	String csrfSession = (String)session.getAttribute("_csrf_token");
	if (csrfSession == null || csrf == null || !csrfSession.equals(csrf)) {
		session.setAttribute("_toast", "잘못된 요청입니다. (CSRF)");
		session.setAttribute("_toast_type", "오류");
		response.sendRedirect(root + "/user/order.jsp");
		return;
	}
	if (phone == null || !phone.matches("\\d+") || orderPw == null || orderPw.isEmpty()) {
		session.setAttribute("_toast", "입력값을 확인해주세요.");
		session.setAttribute("_toast_type", "오류");
		response.sendRedirect(root + "/user/order.jsp");
		return;
	}
	response.sendRedirect(root + "/user/order.jsp?phone=" + phone + "&orderPw=" + java.net.URLEncoder.encode(orderPw, "UTF-8"));
%>