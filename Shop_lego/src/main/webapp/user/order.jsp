<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>주문 내역</title>
	<jsp:include page="/layout/meta.jsp" />
	<jsp:include page="/layout/link.jsp" />
</head>
<body>   
	<% 
	String root = request.getContextPath();
	String loginId = (String) session.getAttribute("loginId");
	boolean login = (loginId != null && !loginId.isEmpty());
	String orderPhone = request.getParameter("phone");
	String orderPw = request.getParameter("orderPw");

	// 간단한 주문 내역 목록 (Map 기반)
	List<Map<String,Object>> orderList = new ArrayList<>();
	int orderCount = 0;
	
	// 세션에서 최근 주문 정보 가져오기 (임시 데이터)
	if (login) {
		@SuppressWarnings("unchecked")
		List<Map<String,Object>> userOrders = (List<Map<String,Object>>) session.getAttribute("userOrders");
		if (userOrders != null) {
			orderList = userOrders;
		}
	} else if (orderPhone != null && !orderPhone.trim().isEmpty() && orderPw != null && !orderPw.trim().isEmpty()) {
		// 비회원 주문 조회 (임시 구현)
		if (orderPhone.matches("\\d+") && orderPw.length() > 0) {
			// 임시 주문 데이터 생성
			Map<String,Object> order = new HashMap<>();
			order.put("orderNo", "ORD" + orderPhone.substring(orderPhone.length()-4));
			order.put("productName", "LEGO Batman Mobile");
			order.put("price", 119107);
			order.put("quantity", 1);
			order.put("total", 119107);
			orderList.add(order);
		}
	}
	orderCount = orderList.size();
	%>
	
	<%@ include file="/layout/header.jsp" %>
	
	<div class="row m-0 mypage">
		<div class="sidebar border border-right col-md-3 col-lg-2 p-0 bg-body-tertiary">
			<div class="d-flex flex-column flex-shrink-0 p-3 bg-body-tertiary">
			    <ul class="nav nav-pills flex-column mb-auto">
			      <!-- 로그인 시 -->
			      <% if( login ) { %>
			      <li class="nav-item">
			        <a href="<%= root %>/user/index.jsp" class="nav-link link-body-emphasis">
			          마이 페이지
			        </a>
			      </li>
			      <li class="nav-item">
			        <a href="<%= root %>/user/update.jsp" class="nav-link link-body-emphasis">
			          회원정보 수정
			        </a>
			      </li>
			      <% }  %>
			      
			      <li>
			        <a href="#" class="nav-link active" aria-current="page" >
			          주문내역
			        </a>
			      </li>
			    </ul>
			    <hr>
			  </div>
		</div>
		
		<div class="col-md-9 ms-sm-auto col-lg-10 p-0 m-0">
			<div class="px-4 py-3 my-3 text-center">
				<h1 class="display-5 fw-bold text-body-emphasis">주문 내역</h1>
				<div class="col-lg-6 mx-auto">
					<% if( !login ) { %>	
						<p class="lead mb-4">비회원 주문하신 경우, 전화번호와 주문 비밀번호를 입력해주세요.</p>
					<% } %>
				</div>
			</div>
			
			<!-- 주문 내역 영역 -->
			<div class="container shop m-auto mb-5">
						<form action="<%= root %>/user/order_pro.jsp" method="post" onsubmit="return (this.phone.value.match(/^\d+$/) && this.orderPw.value.length>0)">
							<%@ include file="/layout/csrf.jspf" %>
					<% if( !login ) { %>
						<div class="mb-5">
							<table class="table">
								<tr>
									<td>전화번호 :</td>
									<td>
											<input type="text" class="form-control" name="phone" placeholder="- 생략하고 숫자만 입력해주세요." pattern="\d+">
									</td>
								</tr>
								<tr>
									<td>주문 비밀번호 :</td>
									<td>
											<input type="password" class="form-control" name="orderPw" placeholder="주문 비밀번호를 입력해주세요." minlength="2">
											<input type="hidden" name="_csrf" value="<%= csrf %>">
									</td>
								</tr>
							</table>
							<div class="btn-box d-grid gap-2">
								<button type="submit" class="btn btn-outline-primary btn-lg px-4 gap-3">조회</button>
							</div>
						</div>
					<% } %>
					</form>
				<% if( login || ( orderPhone != null && !orderPhone.isEmpty() ) ) { %>
				<!-- 주문 내역 목록 -->
				<table class="table table-striped table-hover table-bordered text-center align-middle">
					<thead>
						<tr class="table-primary">
							<th>주문번호</th>
							<th>상품</th>
							<th>가격</th>
							<th>수량</th>
							<th>소계</th>
							<th>비고</th>
						</tr>
					</thead>
					<tbody>
						<%
							int sum = 0;
							for (Map<String,Object> order : orderList) {
								String orderNo = (String) order.get("orderNo");
								String productName = (String) order.get("productName");
								Integer price = (Integer) order.get("price");
								Integer quantity = (Integer) order.get("quantity");
								Integer total = (Integer) order.get("total");
								
								if (price != null && quantity != null && total != null) {
									sum += total.intValue();
						%>
						<tr>
							<td><%= orderNo %></td>			
							<td><%= productName %></td>			
							<td><%= String.format("%,d원", price.intValue()) %></td>			
							<td><%= quantity.intValue() %></td>			
							<td><%= String.format("%,d원", total.intValue()) %></td>			
							<td></td>			
						</tr>
						<%
								}
							}
						%>
					</tbody>
					<tfoot>
						<%
							if( orderList.isEmpty() ) {
						%>
						<tr>
							<td colspan="6">추가된 상품이 없습니다.</td>	
						</tr>
						<% } else { %>
						<tr>
							<td colspan="3" class="text-end">총액</td>
							<td colspan="2" class="fw-bold"><%= String.format("%,d원", sum) %></td>
							<td></td>
						</tr>
						<%
							}
						%>
					</tfoot>
				</table>
				
				<% } %>
			</div>
			
			<jsp:include page="/layout/footer.jsp" />
		</div>
	</div>
	
	
	
	<jsp:include page="/layout/script.jsp" />
	
	

	<script>
		
		let form = document.updateForm
		
		// 성별 선택
		let tempGender = document.getElementById('temp-gender')
		let radioFemale = document.getElementById('gender-female')
		let radioMale = document.getElementById('gender-male')
		// alert(tempGender.value)
		if( tempGender.value == '남' )		radioMale.checked = true
		if( tempGender.value == '여' )		radioFemale.checked = true
		
		
		// 생일 월 (select) 선택
		let tempMonth = document.getElementById('temp-month')
		let selectMonth = form.month
		selectMonth.value = tempMonth.value
		
		
		// 메일 도메인 (select) 선택
		let tempEmail2 = document.getElementById('temp-email2')
		let selectEmail2 = form.email2
		selectEmail2.value = tempEmail2.value
		
		
		// 탈퇴 체크
		function alertDel() {

			let form = document.updateForm

			let check = confirm('정말 탈퇴하시겠습니까?')

			if( check ) {
				form.action = 'delete.jsp'
				form.submit()
			}

		}
	
	</script>
</body>
</html>








