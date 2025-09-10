<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<!-- ProductRepository / Product imports removed (using static VProd list) -->
<%
    request.setCharacterEncoding("UTF-8");
    String root = request.getContextPath();
    String keyword = request.getParameter("keyword");
    // CSRF token
    String csrf = (String)session.getAttribute("_csrf_token");
    if (csrf == null) {
        csrf = java.util.UUID.randomUUID().toString();
        session.setAttribute("_csrf_token", csrf);
    }
    // 제품 목록을 이미지 파일명 기반으로 구성 (정적)
    // 파일명 -> 가공된 상품명, 카테고리, 가격(임의) 매핑
    String[] fileNames = {
        "classic.png",
        "batmanmobile01.png","batmanmobile02.png","batmanmobile03.png","batmanarkhamasylum.png",
        "animalcrossing.png","natureofcrossing.png",
        "harrypotterfiregourmet.png","harrypotterhogmidtown.png","harrypotterwizzardtounerment.png",
        "marvelironman01.png","marvelstarktower.png","marvelspidermanacross.png",
        "onepieceluffy01.png","onepiecesunny.png","onepiecebaratie.png","onepiecehut.png","oncepiecebuggy.png","oncepiecearlongpark.png",
        "zeldagreatedeku.png"
    };
    
    // 상품 정보 생성 클래스 (cart_action.jsp와 동일한 로직)
    class VProd { 
        String id; String name; int price; String img; 
        VProd(String f){
            this.img=f; 
            this.id=f.substring(0,f.lastIndexOf('.'));
            String base=id; 
            String nm=base
                .replace("batman","LEGO Batman ")
                .replace("mobile","Mobile ")
                .replace("arkhamasylum","Arkham Asylum")
                .replace("animalcrossing","Animal Crossing")
                .replace("natureofcrossing","Nature of Crossing")
                .replace("classic","Classic")
                .replace("harrypotter","Harry Potter ")
                .replace("firegourmet","Fire Gourmet")
                .replace("hogmidtown","Hog Midtown")
                .replace("wizzardtounerment","Wizard Tournament")
                .replace("marvel","Marvel ")
                .replace("ironman","Iron Man ")
                .replace("starktower","Stark Tower")
                .replace("spidermanacross","Spider-Man Across")
                .replace("onepiece","OnePiece ")
                .replace("luffy","Luffy ")
                .replace("sunny","Sunny")
                .replace("baratie","Baratie")
                .replace("hut","Hut")
                .replace("buggy","Buggy")
                .replace("arlongpark","Arlong Park")
                .replace("zeldagreatedeku","Zelda Great Deku")
                .replaceAll("[-_]+"," ").trim();
            int h=Math.abs(base.hashCode()); 
            int price=29900+(h%130000);
            this.name=nm.replaceAll("\\s+"," ").trim(); 
            this.price=price;
        }
    }
    
    List<Map<String,Object>> all = new java.util.ArrayList<>();
    for(String f: fileNames){ 
        VProd vp = new VProd(f);
        Map<String,Object> m = new java.util.HashMap<>();
        m.put("id", vp.id);
        m.put("name", vp.name);
        m.put("category", "LEGO");
        m.put("price", Integer.valueOf(vp.price));
        m.put("img", vp.img);
        all.add(m);
    }
    // 검색 필터 (simplified)
    if (keyword != null && !keyword.trim().isEmpty()) {
        String kw = keyword.trim().toLowerCase();
        List<Map<String,Object>> filtered = new java.util.ArrayList<>();
        for (Map<String,Object> v : all) {
            String nm = ((String)v.get("name")).toLowerCase();
            if (nm.contains(kw)) {
                filtered.add(v);
            }
        }
        all = filtered;
    }
    // 페이지 번호 (JSP implicit object 'page' 이름과 충돌 피하기 위해 pageNo 사용)
    int pageNo = 1, size = 8;
    try { pageNo = Integer.parseInt(request.getParameter("page")); } catch(Exception ignore) {}
    if (pageNo < 1) pageNo = 1;
    int total = all.size();
    int totalPages = (int)Math.ceil(total / (double)size);
    if (pageNo > totalPages && totalPages > 0) pageNo = totalPages;
    int from = Math.min((pageNo-1)*size, total);
    int to = Math.min(from + size, total);
    List<Map<String,Object>> products = (from < to) ? new java.util.ArrayList<>(all.subList(from, to)) : new java.util.ArrayList<>();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>LEGO Shop - Products</title>
    <jsp:include page="/layout/meta.jsp" />
    <jsp:include page="/layout/link.jsp" />
    <style>
        .product-card img { object-fit: cover; width: 100%; height: 200px; }
    </style>
    </head>
<body>
    <%@ include file="/layout/header.jsp" %>
    <%@ include file="/layout/toast.jspf" %>
    <!-- debug block removed for production -->

    <div class="container py-4">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h2 class="m-0">LEGO Products</h2>
            <form class="d-flex" role="search" action="<%= root %>/shop/products.jsp" method="get">
                <input class="form-control me-2" type="search" name="keyword" placeholder="Search"
                       value="<%= keyword == null ? "" : keyword %>">
                <button class="btn btn-outline-primary" type="submit">Search</button>
            </form>
        </div>
                <div class="row g-3">
            <%
                if (products == null || products.isEmpty()) {
            %>
            <div class="col-12 text-center text-muted py-5">상품이 없습니다.</div>
            <%
                } else {
                    for (java.util.Map<String,Object> p : products) {
            %>
            <div class="col-12 col-sm-6 col-md-4 col-lg-3">
                <div class="card product-card h-100">
                    <img class="card-img-top" alt="<%= (String)p.get("name") %>" src="<%= root %>/static/img/legoimg/<%= (String)p.get("img") %>" onerror="this.src='<%= root %>/static/img/no-image.jpg'">
                    <div class="card-body d-flex flex-column">
                        <h5 class="card-title"><%= (String)p.get("name") %></h5>
                        <p class="card-text text-muted mb-2"><%= (String)p.get("category") %></p>
                        <p class="fw-bold mb-3"><%= String.format("%,d원", ((Integer)p.get("price")).intValue()) %></p>
                        <div class="mt-auto d-grid gap-2">
                            <form action="<%= root %>/shop/cart_action.jsp" method="post" class="d-grid gap-2">
                                                        <input type="hidden" name="action" value="add">
                                                        <input type="hidden" name="id" value="<%= (String)p.get("id") %>">
                                                                                    <input type="hidden" name="_csrf" value="<%= csrf %>">
                                                        <input type="hidden" name="qty" value="1">
                                                        <button class="btn btn-outline-primary">장바구니</button>
                                                        <button class="btn btn-primary" name="direct" value="checkout">바로구매</button>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
            <%
                    }
                }
            %>
        </div>

                <!-- pagination -->
                <nav class="mt-4" aria-label="pagination">
                    <ul class="pagination justify-content-center">
                        <li class="page-item <%= pageNo<=1?"disabled":"" %>">
                            <a class="page-link" href="<%= root %>/shop/products.jsp?keyword=<%= keyword==null?"":java.net.URLEncoder.encode(keyword, "UTF-8") %>&page=<%= Math.max(1, pageNo-1) %>">Prev</a>
                        </li>
                        <%
                            int start = Math.max(1, pageNo - 2);
                            int end = Math.min(totalPages, start + 4);
                            // Adjust start if near the end
                            start = Math.max(1, end - 4);
                            for (int i = start; i <= end; i++) {
                        %>
                        <li class="page-item <%= i==pageNo?"active":"" %>">
                            <a class="page-link" href="<%= root %>/shop/products.jsp?keyword=<%= keyword==null?"":java.net.URLEncoder.encode(keyword, "UTF-8") %>&page=<%= i %>"><%= i %></a>
                        </li>
                        <%
                            }
                        %>
                        <li class="page-item <%= pageNo>=totalPages||totalPages==0?"disabled":"" %>">
                            <a class="page-link" href="<%= root %>/shop/products.jsp?keyword=<%= keyword==null?"":java.net.URLEncoder.encode(keyword, "UTF-8") %>&page=<%= Math.min(totalPages, pageNo+1) %>">Next</a>
                        </li>
                    </ul>
                </nav>

    <jsp:include page="/layout/footer.jsp" />
    <jsp:include page="/layout/script.jsp" />
</body>
</html>
