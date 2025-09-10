<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
  // Use unique names to avoid collisions in statically-included JSPs
  Object _hdrCartObj = session.getAttribute("cartList");
  int _hdrCartCount = 0;
  if (_hdrCartObj instanceof java.util.List) {
    _hdrCartCount = ((java.util.List<?>)_hdrCartObj).size();
  }
  String _hdrRoot = request.getContextPath();
  String _hdrLoginId = (String) session.getAttribute("loginId");
  String _hdrKeyword = request.getParameter("keyword");
  _hdrKeyword = _hdrKeyword == null ? "" : _hdrKeyword;
%>
<nav class="navbar bg-dark navbar-expand-lg bg-body-tertiary" data-bs-theme="dark">
  <div class="container-fluid">
    <a class="navbar-brand d-flex align-items-center" href="<%= _hdrRoot %>">
      <img src="<%= _hdrRoot %>/static/img/logo.png" alt="logo" width="32" height="32" class="me-2">
      LEGO Shop
    </a>
    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarSupportedContent" aria-controls="navbarSupportedContent" aria-expanded="false" aria-label="Toggle navigation">
      <span class="navbar-toggler-icon"></span>
    </button>
    <div class="collapse navbar-collapse" id="navbarSupportedContent">
      <ul class="navbar-nav me-auto mb-2 mb-lg-0">
        <li class="nav-item">
          <a class="nav-link active" aria-current="page" href="<%= _hdrRoot %>/shop/products.jsp">Products</a>
        </li>
      </ul>
       <ul class="navbar-nav d-flex align-items-center px-3">
       	<%
        	if( _hdrLoginId == null || _hdrLoginId.equals("") ) {
       	%>
       	<!-- 비로그인 시 -->
        <li class="nav-item">
          <a class="nav-link" aria-current="page" href="<%= _hdrRoot %>/user/login.jsp">로그인</a>
        </li>
        <li class="nav-item">
          <a class="nav-link" aria-current="page" href="<%= _hdrRoot %>/user/join.jsp">회원가입</a>
        </li>
        <li class="nav-item">
          <a class="nav-link" aria-current="page" href="<%= _hdrRoot %>/user/order.jsp">주문내역</a>
        </li>
        <%
       		} else {
        %>
        <!-- 로그인 시 -->
<!--         <li class="nav-item"> -->
<%--           <a class="nav-link" aria-current="page" href="<%= root %>/user/update.jsp"><%= loginId %></a> --%>
<!--         </li> -->
        <li class="nav-item">
        <div class="dropdown">
      <a href="#" class="d-flex align-items-center link-body-emphasis text-decoration-none dropdown-toggle" data-bs-toggle="dropdown" aria-expanded="false">
        <img src="https://github.com/mdo.png" alt="" width="32" height="32" class="rounded-circle me-2">
        <strong><%= _hdrLoginId %></strong>
      </a>
        <ul class="dropdown-menu text-small shadow">
          <li><a class="dropdown-item" href="<%= _hdrRoot %>/user/index.jsp">마이 페이지</a></li>
          <li><a class="dropdown-item" href="<%= _hdrRoot %>/user/update.jsp">회원정보 수정</a></li>
          <li><a class="dropdown-item" href="<%= _hdrRoot %>/user/order.jsp">주문내역</a></li>
	        <li><hr class="dropdown-divider"></li>
          <li><a class="dropdown-item" href="<%= _hdrRoot %>/user/logout.jsp">로그아웃</a></li>
	      </ul>
	    </div>
        </li>
        
        
<!--         <li class="nav-item"> -->
<%--           <a class="nav-link" aria-current="page" href="<%= root %>/user/logout.jsp">로그아웃</a> --%>
<!--         </li> -->
        <%
        	}
        %>
        <li class="nav-item">
        	<a class="nav-link position-relative" aria-current="page" href="<%= _hdrRoot %>/shop/cart.jsp">
	        	<i class="material-symbols-outlined">shopping_bag</i>
          	<span class="cart-count"><%= _hdrCartCount %></span>
	        </a>
        </li>
      </ul>
  <form class="d-flex" role="search" action="<%= _hdrRoot %>/shop/products.jsp" method="get">
        <input class="form-control me-2" type="search" name="keyword" placeholder="Search" aria-label="Search"
				value="<%= _hdrKeyword %>">
        <button class="btn btn-outline-success" type="submit">Search</button>
      </form>
    </div>
  </div>
</nav>




