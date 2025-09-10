<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String root = request.getContextPath();
    
    // 자동 로그인, 토큰 쿠키 삭제
    Cookie[] cookies = request.getCookies();
    if (cookies != null) {
        for (Cookie cookie : cookies) {
            if ("savedId".equals(cookie.getName()) || "remember-id".equals(cookie.getName())) {
                cookie.setValue("");
                cookie.setMaxAge(0);
                cookie.setPath(root + "/");
                response.addCookie(cookie);
            }
        }
    }
    
    // 세션 무효화
    session.invalidate();
    
    // 메인 페이지로 리다이렉트
    response.sendRedirect(root + "/");
%>