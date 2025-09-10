<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    request.setCharacterEncoding("UTF-8");
    String root = request.getContextPath();
    String action = request.getParameter("action");
    if (action == null) action = "";
    // CSRF validation
    String csrf = request.getParameter("_csrf");
    String csrfSession = (String)session.getAttribute("_csrf_token");
    if (csrfSession == null || csrf == null || !csrfSession.equals(csrf)) {
        session.setAttribute("_toast", "잘못된 요청입니다. (CSRF)");
        session.setAttribute("_toast_type", "오류");
        response.sendRedirect(root + "/shop/cart.jsp");
        return;
    }

    // Use a Map-based cart item to avoid classloader/casting issues between JSPs
    @SuppressWarnings("unchecked")
    List<Map<String,Object>> cart = (List<Map<String,Object>>) session.getAttribute("cartList");
    if (cart == null) { cart = new ArrayList<>(); }
    // Static catalog mapping (must mirror products.jsp)
    String[] fileNames = {
        "classic.png",
        "batmanmobile01.png","batmanmobile02.png","batmanmobile03.png","batmanarkhamasylum.png",
        "animalcrossing.png","natureofcrossing.png",
        "harrypotterfiregourmet.png","harrypotterhogmidtown.png","harrypotterwizzardtounerment.png",
        "marvelironman01.png","marvelstarktower.png","marvelspidermanacross.png",
        "onepieceluffy01.png","onepiecesunny.png","onepiecebaratie.png","onepiecehut.png","oncepiecebuggy.png","oncepiecearlongpark.png",
        "zeldagreatedeku.png"
    };
    class VProd { String id; String name; int price; String img; VProd(String f){
        this.img=f; this.id=f.substring(0,f.lastIndexOf('.'));
        String base=id; String nm=base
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
        int h=Math.abs(base.hashCode()); int price=29900+(h%130000);
        this.name=nm.replaceAll("\\s+"," ").trim(); this.price=price;
    }}
    java.util.Map<String,VProd> map = new java.util.HashMap<>();
    for(String f: fileNames){ VProd v=new VProd(f); map.put(v.id, v); }

    if ("add".equals(action)) {
        String id = request.getParameter("id");
        int qty = 1;
        try { qty = Integer.parseInt(request.getParameter("qty")); } catch(Exception ignore) {}
        if (id != null) {
            Map<String,Object> found = null;
            for (Map<String,Object> item : cart) { if (id.equals((String)item.get("id"))) { found = item; break; } }
            if (found == null) {
                VProd vp = map.get(id);
                if (vp != null) {
                    Map<String,Object> m = new HashMap<>();
                    m.put("id", vp.id);
                    m.put("name", vp.name);
                    m.put("price", Integer.valueOf(vp.price));
                    m.put("quantity", Integer.valueOf(Math.max(1,qty)));
                    m.put("img", vp.img);
                    cart.add(m);
                }
            } else {
                int cur = ((Integer)found.get("quantity")).intValue();
                found.put("quantity", Integer.valueOf(cur + Math.max(1,qty)));
            }
        }
    session.setAttribute("cartList", cart);
    session.setAttribute("_toast", "장바구니에 담았습니다.");
    session.setAttribute("_toast_type", "성공");
        if ("checkout".equals(request.getParameter("direct"))) {
            response.sendRedirect(root + "/shop/checkout.jsp");
        } else {
            response.sendRedirect(root + "/shop/cart.jsp");
        }
        return;
    }

    if ("update".equals(action)) {
        String id = request.getParameter("id");
        int qty = 1;
        try { qty = Integer.parseInt(request.getParameter("qty")); } catch(Exception ignore) {}
        for (Map<String,Object> item : cart) { if (id.equals((String)item.get("id"))) { item.put("quantity", Integer.valueOf(Math.max(1, qty))); break; } }
    session.setAttribute("cartList", cart);
    session.setAttribute("_toast", "수량이 변경되었습니다.");
    session.setAttribute("_toast_type", "성공");
        response.sendRedirect(root + "/shop/cart.jsp");
        return;
    }

    if ("remove".equals(action)) {
        String id = request.getParameter("id");
        cart.removeIf(p -> id.equals((String)p.get("id")));
    session.setAttribute("cartList", cart);
    session.setAttribute("_toast", "상품이 삭제되었습니다.");
    session.setAttribute("_toast_type", "성공");
        response.sendRedirect(root + "/shop/cart.jsp");
        return;
    }

    if ("clear".equals(action)) {
        cart.clear();
    session.setAttribute("cartList", cart);
    session.setAttribute("_toast", "장바구니가 비워졌습니다.");
    session.setAttribute("_toast_type", "성공");
        response.sendRedirect(root + "/shop/cart.jsp");
        return;
    }

    response.sendRedirect(root + "/shop/cart.jsp");
%>
