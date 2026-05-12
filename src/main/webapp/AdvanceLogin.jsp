<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="DBConnection.jsp" %>

<%
String msg = "";

if(request.getMethod().equalsIgnoreCase("POST")) {

    String username = request.getParameter("username");
    String password = request.getParameter("password");
    String role     = request.getParameter("role");

    int role_num = 0;

    if(role.equals("Admin")) role_num = 1;
    else if(role.equals("Doctor")) role_num = 2;
    else if(role.equals("Receptionist")) role_num = 3;
    else if(role.equals("Custom")) role_num = 4;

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

            session.setAttribute("username", username);
            session.setAttribute("role", role);

            response.sendRedirect("Main.jsp");
            return;

        } else {
            msg = "Invalid Username / Password / Role";
        }

    } catch(Exception e) {
        msg = "Database Error : " + e.getMessage();
    }
}
%>

<!DOCTYPE html>
<html>
<head>

<title>HMS Login</title>

<link rel="stylesheet" href="LOGINUI.css">

<link rel="stylesheet"
href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

</head>

<body>

<div class="login-container">

    <!-- LEFT PANEL -->
    <div class="login-left">

        <div class="logo">
            <i class="fa-solid fa-hospital"></i>
            <h1>HMS</h1>
        </div>

        <h2>Hospital Management System</h2>
        <p>Smart Healthcare Administration Platform</p>

        <div class="circle c1"></div>
        <div class="circle c2"></div>

    </div>


    <!-- RIGHT PANEL -->
    <div class="login-right">

        <div class="login-card">

            <h2>Login</h2>

            <% if(!msg.equals("")) { %>
            <p class="error"><%= msg %></p>
            <% } %>

            <form method="POST">

                <div class="input-group">
                    <i class="fa fa-user"></i>
                    <input type="text" name="username" placeholder="Username" required>
                </div>

                <div class="input-group">
                    <i class="fa fa-lock"></i>
                    <input type="password" name="password" placeholder="Password" required>
                </div>

                <div class="input-group">
                    <i class="fa fa-user-shield"></i>

                    <select name="role" required>
                        <option value="">Select Role</option>
                        <option>Admin</option>
                        <option>Doctor</option>
                        <option>Receptionist</option>
                        <option>Custom</option>
                    </select>

                </div>

                <button class="login-btn">
                    <i class="fa fa-sign-in"></i> Login
                </button>

            </form>

            <div class="login-footer">
                <a href="#">Forgot Password?</a>
                <p>© 2026 HMS Software</p>
            </div>

        </div>

    </div>

</div>

</body>
</html>