<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/layout/csrf.jspf" %>
<%
    String root = request.getContextPath();
    
    // CSRF 토큰 검증
    String submitCsrf = request.getParameter("_csrf");
    String sessionCsrf = (String)session.getAttribute("_csrf_token");
    if (sessionCsrf == null || submitCsrf == null || !sessionCsrf.equals(submitCsrf)) {
        session.setAttribute("_toast", "잘못된 요청입니다. (CSRF)");
        session.setAttribute("_toast_type", "오류");
        response.sendRedirect(root + "/user/join.jsp");
        return;
    }
    
    // 폼 데이터 받기
    String userId = request.getParameter("id");
    String password = request.getParameter("pw");
    String passwordCheck = request.getParameter("pw_check");
    String name = request.getParameter("name");
    String gender = request.getParameter("gender");
    String birth = request.getParameter("birth");
    String month = request.getParameter("month");
    String day = request.getParameter("day");
    String email = request.getParameter("email");
    String emailDomain = request.getParameter("email_domain");
    String phone = request.getParameter("phone");
    String address = request.getParameter("address");
    
    // 유효성 검사
    boolean hasError = false;
    String errorMsg = "";
    
    if (userId == null || userId.trim().isEmpty()) {
        errorMsg = "아이디를 입력해주세요.";
        hasError = true;
    } else if (password == null || password.trim().isEmpty()) {
        errorMsg = "비밀번호를 입력해주세요.";
        hasError = true;
    } else if (!password.equals(passwordCheck)) {
        errorMsg = "비밀번호가 일치하지 않습니다.";
        hasError = true;
    } else if (name == null || name.trim().isEmpty()) {
        errorMsg = "이름을 입력해주세요.";
        hasError = true;
    }
    
    if (hasError) {
        session.setAttribute("_toast", errorMsg);
        session.setAttribute("_toast_type", "오류");
        response.sendRedirect(root + "/user/join.jsp");
        return;
    }
    
    try {
        // 간단한 사용자 정보 저장 (세션에 임시 저장)
        String fullEmail = email + "@" + emailDomain;
        String fullBirth = birth + "-" + String.format("%02d", Integer.parseInt(month)) + "-" + String.format("%02d", Integer.parseInt(day));
        
        // 기존 사용자 목록 가져오기 (세션에서)
        @SuppressWarnings("unchecked")
        java.util.List<java.util.Map<String,String>> users = (java.util.List<java.util.Map<String,String>>) application.getAttribute("userList");
        if (users == null) {
            users = new java.util.ArrayList<java.util.Map<String,String>>();
        }
        
        // 중복 아이디 체크
        for (java.util.Map<String,String> existingUser : users) {
            if (userId.equals(existingUser.get("id"))) {
                session.setAttribute("_toast", "이미 사용중인 아이디입니다.");
                session.setAttribute("_toast_type", "오류");
                response.sendRedirect(root + "/user/join.jsp");
                return;
            }
        }
        
        // 새 사용자 정보 생성
        java.util.Map<String,String> newUser = new java.util.HashMap<String,String>();
        newUser.put("id", userId);
        newUser.put("password", password);  // 실제로는 암호화해야 함
        newUser.put("name", name);
        newUser.put("gender", gender);
        newUser.put("birth", fullBirth);
        newUser.put("email", fullEmail);
        newUser.put("phone", phone);
        newUser.put("address", address);
        newUser.put("regDate", new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new java.util.Date()));
        
        // 사용자 목록에 추가
        users.add(newUser);
        application.setAttribute("userList", users);
        
        // 성공 메시지
        session.setAttribute("_toast", "회원가입이 완료되었습니다. 로그인해주세요.");
        session.setAttribute("_toast_type", "성공");
        response.sendRedirect(root + "/user/login.jsp");
        
    } catch (Exception e) {
        session.setAttribute("_toast", "회원가입 처리 중 오류가 발생했습니다: " + e.getMessage());
        session.setAttribute("_toast_type", "오류");
        response.sendRedirect(root + "/user/join.jsp");
    }
%>