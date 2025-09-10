<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ include file="/layout/csrf.jspf" %>
<%
    String root = request.getContextPath();
    
    // CSRF 토큰 검증
    String submitCsrf = request.getParameter("_csrf");
    String sessionCsrf = (String)session.getAttribute("_csrf_token");
    if (sessionCsrf == null || submitCsrf == null || !sessionCsrf.equals(submitCsrf)) {
        session.setAttribute("_toast", "잘못된 요청입니다. (CSRF)");
        session.setAttribute("_toast_type", "오류");
        response.sendRedirect(root + "/user/login.jsp");
        return;
    }
    
    // 폼 데이터 받기
    String id = request.getParameter("id");
    String pw = request.getParameter("pw");
    String rememberMe = request.getParameter("remember-me");
    
    // 유효성 검사
    if (id == null || id.trim().isEmpty()) {
        session.setAttribute("_toast", "아이디를 입력해주세요.");
        session.setAttribute("_toast_type", "오류");
        response.sendRedirect(root + "/user/login.jsp");
        return;
    }
    
    if (pw == null || pw.trim().isEmpty()) {
        session.setAttribute("_toast", "비밀번호를 입력해주세요.");
        session.setAttribute("_toast_type", "오류");
        response.sendRedirect(root + "/user/login.jsp");
        return;
    }
    
    try {
        // 사용자 목록에서 로그인 확인 (application 스코프에서 가져오기)
        @SuppressWarnings("unchecked")
        List<Map<String,String>> users = (List<Map<String,String>>) application.getAttribute("userList");
        
        boolean loginSuccess = false;
        Map<String,String> loginUser = null;
        
        if (users != null) {
            // 등록된 회원으로 로그인 시도
            for (Map<String,String> user : users) {
                if (id.equals(user.get("id")) && pw.equals(user.get("password"))) {
                    loginSuccess = true;
                    loginUser = user;
                    break;
                }
            }
        }
        
        // 테스트용 기본 계정 (admin/admin)
        if (!loginSuccess && "admin".equals(id) && "admin".equals(pw)) {
            loginSuccess = true;
            loginUser = new HashMap<String,String>();
            loginUser.put("id", "admin");
            loginUser.put("name", "관리자");
            loginUser.put("email", "admin@shop.com");
        }
        
        if (loginSuccess) {
            // 로그인 성공
            session.setAttribute("loginId", loginUser.get("id"));
            session.setAttribute("loginUser", loginUser);
            
            // 아이디 저장 (쿠키)
            if ("on".equals(rememberMe)) {
                Cookie idCookie = new Cookie("savedId", id);
                idCookie.setMaxAge(60 * 60 * 24 * 7); // 7일
                idCookie.setPath(root + "/");
                response.addCookie(idCookie);
            } else {
                // 기존 쿠키 삭제
                Cookie idCookie = new Cookie("savedId", "");
                idCookie.setMaxAge(0);
                idCookie.setPath(root + "/");
                response.addCookie(idCookie);
            }
            
            session.setAttribute("_toast", loginUser.get("name") + "님, 환영합니다!");
            session.setAttribute("_toast_type", "성공");
            
            // 이전 페이지로 리다이렉트 또는 메인 페이지로
            String returnUrl = (String) session.getAttribute("returnUrl");
            session.removeAttribute("returnUrl");
            
            if (returnUrl != null && !returnUrl.isEmpty()) {
                response.sendRedirect(returnUrl);
            } else {
                response.sendRedirect(root + "/");
            }
            
        } else {
            // 로그인 실패
            session.setAttribute("_toast", "아이디 또는 비밀번호가 일치하지 않습니다.");
            session.setAttribute("_toast_type", "오류");
            response.sendRedirect(root + "/user/login.jsp");
        }
        
    } catch (Exception e) {
        session.setAttribute("_toast", "로그인 처리 중 오류가 발생했습니다: " + e.getMessage());
        session.setAttribute("_toast_type", "오류");
        response.sendRedirect(root + "/user/login.jsp");
    }
%>





