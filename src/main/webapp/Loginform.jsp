<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="DBConnection.jsp" %>

<%
String msg = "";

// Execute only when form is submitted
if(request.getMethod().equalsIgnoreCase("POST")) {

    String username = request.getParameter("username");
    String password = request.getParameter("password");
    String role     = request.getParameter("role");

    int role_num = 0;

    if(role.equals("Admin")){
        role_num = 1;
    } else if(role.equals("Doctor")){
        role_num = 2;
    } else if(role.equals("Receptionist")){
        role_num = 3;
    } else if(role.equals("Patient")){
        role_num = 4;
    }

    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        String sql = "SELECT * FROM LOGINDETAILS WHERE USER_DET=? AND PASSWORD_DET=? AND ROLE_DET=?";

        ps = con.prepareStatement(sql);
        ps.setString(1, username);
        ps.setString(2, password);
        ps.setString(3, String.valueOf(role_num));

        rs = ps.executeQuery();

        if(rs.next()) {

            // ===== SUCCESS LOGIN =====
            session.setAttribute("username", username);
            session.setAttribute("role", role);

            // 🔥 REDIRECT TO NEXT PAGE
            response.sendRedirect("Main.html");
            return;

        } else {
            msg = "Invalid Username / Password / Role";
        }

    } catch(Exception e) {
        msg = "Database Error: " + e.getMessage();
    }
    finally {
        if(rs != null) rs.close();
        if(ps != null) ps.close();
        if(con != null) con.close();
    }
}else{
	System.out.print("Func---");
}
%>

<!DOCTYPE html>
<html>
<head>
<title>HMS Admin Login</title>

<link rel="stylesheet" href="Styles2.css">

<link rel="stylesheet"
 href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

</head>

<body class="login-body">

<div class="login-wrapper">
<div class="login-card">

<div class="login-header">
<i class="fa-solid fa-hospital"></i>
<h2>Hospital Management System</h2>
</div>

<% if(!msg.equals("")) { %>
<p style="color:red;text-align:center"><%= msg %></p>
<% } %>

<form method="POST">

<div class="input-box">
<i class="fa fa-user"></i>
<input type="text" name="username" placeholder="Username" required>
</div>

<div class="input-box">
<i class="fa fa-lock"></i>
<input type="password" name="password" placeholder="Password" required>
</div>

<div class="input-box">
<i class="fa fa-user-shield"></i>

<select name="role" required>
<option value="">Select Role</option>
<option>Admin</option>
<option>Doctor</option>
<option>Receptionist</option>
<option>Patient</option>
</select>

</div>

<button class="login-btn">Login</button>

</form>

<div class="login-footer">
<a href="#">Forgot Password?</a>
<p>© 2026 HMS</p>
</div>

</div>
</div>

</body>
</html>
