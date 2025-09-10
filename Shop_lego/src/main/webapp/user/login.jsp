<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/layout/csrf.jspf" %>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>Shop</title>
	<jsp:include page="/layout/meta.jsp" />
	<jsp:include page="/layout/link.jsp" />
</head>
<body>  
	<% 
		String root = request.getContextPath();
		String sessionLoginId = (String) session.getAttribute("loginId");
		if (sessionLoginId != null && !sessionLoginId.isEmpty()) {
			// 이미 로그인 되어 있으면 바로 리다이렉트 후 JSP 출력 중단
			response.sendRedirect(root + "/user/logged.jsp");
			return;
		}
		// 초기값
		String loginId = "";
		String rememberId = "";
		// 쿠키에서 savedId / remember-id 찾기
		javax.servlet.http.Cookie[] cookies = request.getCookies();
		if (cookies != null) {
			for (javax.servlet.http.Cookie c : cookies) {
				if ("savedId".equals(c.getName())) loginId = c.getValue();
				if ("remember-id".equals(c.getName())) rememberId = c.getValue();
			}
		}
		String error = request.getParameter("error");
	%>
	<%@ include file="/layout/header.jsp" %>
	<%@ include file="/layout/toast.jspf" %>
	<div class="px-4 py-5 mt-5 text-center">
		<h1 class="display-5 fw-bold text-body-emphasis">로그인</h1>
	</div>
	
	<!-- 로그인 영역 -->
	<main class="form-signin login-box w-100 m-auto">
	  <form action="login_pro.jsp" method="post">
	    <input type="hidden" name="_csrf" value="<%= csrf %>">
	    <div class="form-floating">
	      <input type="text" class="form-control" id="floatingInput" name="id" 
	      		 value="<%= loginId %>" placeholder="아이디" autofocus>
	      <label for="floatingInput">아이디</label>
	    </div>
	    <div class="form-floating">
	      <input type="password" class="form-control" id="floatingPassword" name="pw" placeholder="비밀번호">
	      <label for="floatingPassword">비밀번호</label>
	    </div>
	
	    <div class="form-check text-start my-3 d-flex justify-content-around">
	    	<div class="item">
	    	  <%
	    	  	if( rememberId != null && rememberId.equals("on") ) {
	    	  %>
			      <input class="form-check-input" type="checkbox" name="remember-id" id="flexCheckDefault1" checked>
		  <%
	    	  	} else {
	    	  %>  
			      <input class="form-check-input" type="checkbox" name="remember-id" id="flexCheckDefault1">
		  <% 
	    	  	}
	    	  %>
		      <label class="form-check-label" for="flexCheckDefault1">아이디 저장</label>
	    	</div>
	    	<div class="item">
		      <input class="form-check-input" type="checkbox" name="remember-me" id="flexCheckDefault2">
		      <label class="form-check-label" for="flexCheckDefault2">자동 로그인</label>
	    	</div>
	      
	    </div>
	    <p class="text-center text-danger">
			<%
				if ("0".equals(error)) {
			%>
				아이디 또는 비밀번호를 잘못 입력했습니다.
			<%
				}
			%>
	    </p>
	    
	    <div class="d-grid gap-2">
		    <button class="btn btn-primary w-100 py-2" type="submit">로그인</button>
		    <a href="<%= root %>/user/join.jsp" class="btn btn-success w-100 py-2">회원가입</a>
	    </div>
	  </form>
	</main>
	
	<jsp:include page="/layout/footer.jsp" />
	<jsp:include page="/layout/script.jsp" />
</body>
</html>








