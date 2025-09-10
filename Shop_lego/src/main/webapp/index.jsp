<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>LEGO Mini Shop</title>
	<jsp:include page="/layout/meta.jsp" />
	<jsp:include page="/layout/link.jsp" />
</head>
<body>   
	
	<%@ include file="/layout/header.jsp" %>
    <div class="px-4 py-5 my-5 text-center">
		<img class="d-block mx-auto mb-4" src="<%= request.getContextPath() %>/static/img/logo.png" alt="logo" width="120" height="120">
		<h1 class="display-5 fw-bold text-body-emphasis">LEGO 미니 쇼핑몰</h1>
		<div class="col-lg-6 mx-auto">
			<p class="lead mb-4">레고 블록처럼 즐겁고 빠르게 쇼핑하세요. DB가 없으면 목업 데이터로, 있으면 MySQL로 동작합니다.</p>
			<div class="d-grid gap-2 d-sm-flex justify-content-sm-center">
				<a href="<%= request.getContextPath() %>/shop/products.jsp" class="btn btn-primary btn-lg px-4 gap-3">상품 보러가기</a>
			</div>
		</div>
	</div>
	<jsp:include page="/layout/footer.jsp" />
	<jsp:include page="/layout/script.jsp" />
</body>
</html>





