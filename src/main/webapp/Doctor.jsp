<%@ page import="java.sql.*" %>
<%@ include file="DBConnection.jsp" %>

<%
String username = (String) session.getAttribute("username");
String Pat="";
String Doc="";
String Appo="";
String Rep="";
String Bills="";
String RoleID="";
// ================= Login INFO =================
PreparedStatement ps6 = con.prepareStatement(
"SELECT PATIENTS, DOCTORS, APPOINMENTS, BILLING, REPORTS, ROLE_DET FROM LOGINDETAILS WHERE USER_DET = ?"
);

ps6.setString(1, username);

ResultSet rs6 = ps6.executeQuery();

if(rs6.next()){
    Pat = rs6.getString("PATIENTS");
    Doc = rs6.getString("DOCTORS");
    Appo = rs6.getString("APPOINMENTS");
    Rep = rs6.getString("REPORTS");
    Bills = rs6.getString("BILLING");
    RoleID=rs6.getString("ROLE_DET");
}

rs6.close();
ps6.close();

String message = "";
PreparedStatement ps = null;
ResultSet rs = null;

try {

    String action = request.getParameter("action");

    if ("add".equals(action)) {
        String name = request.getParameter("doctorName");

        ps = con.prepareStatement("INSERT INTO DOCTORDETAILS (DOCTOR_NAME) VALUES (?)");
        ps.setString(1, name);
        ps.executeUpdate();
        message = "Doctor Added Successfully!";
    }

    if ("delete".equals(action)) {
        int id = Integer.parseInt(request.getParameter("id"));

        ps = con.prepareStatement("DELETE FROM DOCTORDETAILS WHERE ID=?");
        ps.setInt(1, id);
        ps.executeUpdate();
        message = "Doctor Deleted Successfully!";
    }

    if ("update".equals(action)) {
        int id = Integer.parseInt(request.getParameter("id"));
        String name = request.getParameter("doctorName");

        ps = con.prepareStatement("UPDATE DOCTORDETAILS SET DOCTOR_NAME=? WHERE ID=?");
        ps.setString(1, name);
        ps.setInt(2, id);
        ps.executeUpdate();
        message = "Doctor Updated Successfully!";
    }

} catch(Exception e) {
    message = e.getMessage();
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Doctor Management</title>
    <link rel="stylesheet" href="PatientCSSFile.css">
</head>
<body>

<div class="container">

    <!-- Sidebar -->
    <aside class="sidebar">
       <h1 class="logo">&#127973; HMS</h1>
       
      <ul>
<li onclick="location.href='Main.jsp'">Dashboard</li>

<% if("1".equals(Pat)) { %>
<li onclick="location.href='patients.jsp'" >Patients</li>
<% } %>

<% if("1".equals(Doc)) { %>
<li class="active">Doctors</li>
<% } %>

<% if("1".equals(Appo)) { %>
<li onclick="location.href='Appoinments.jsp'">Appointments</li>
<% } %>

<% if("1".equals(Bills)) { %>
<li onclick="location.href='Biling.jsp'">Billing</li>
<% } %>

<% if("1".equals(Rep)) { %>
<li onclick="location.href='Reports.jsp'">Reports</li>
<% } %>

<% if("1".equals(RoleID)) { %>
<li onclick="location.href='LoginCrud.jsp'">User Control</li>
<% } %>

<li onclick="location.href='AdvanceLogin.jsp'">Logout</li>

</ul>
    </aside>

    <!-- Main Content -->
    <main class="main-content">

        <header class="billing-header">
            <h1>Doctor Management</h1>
            <p style="color:green;"><%=message%></p>
        </header>

        <!-- Add Doctor -->
        <section class="card">
            <h2>Add Doctor</h2>
            <form method="post">
                <input type="hidden" name="action" value="add">
                <div class="grid">
                    <input type="text" name="doctorName" placeholder="Doctor Name" required>
                </div>
                <button type="submit" class="btn">Add Doctor</button>
            </form>
        </section>

        <!-- Doctor List -->
        <section class="card">
            <h2>Doctor List</h2>
            <table>
                <thead>
                    <tr>
                        <th style="background-color: #1abc9c;">ID</th>
                        <th style="background-color: #1abc9c;">Doctor Name</th>
                        <th style="background-color: #1abc9c;">Actions</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    ps = con.prepareStatement("SELECT * FROM DOCTORDETAILS");
                    rs = ps.executeQuery();
                    while(rs.next()) {
                %>
                    <tr>
                        <form method="post">
                            <td><%=rs.getInt("ID")%></td>
                            <td>
                                <input type="text" name="doctorName"
                                       value="<%=rs.getString("DOCTOR_NAME")%>">
                            </td>
                            <td>
                                <input type="hidden" name="id"
                                       value="<%=rs.getInt("ID")%>">

                                <button name="action" value="update" class="btn">
                                    Update
                                </button>

                                <button name="action" value="delete"
                                        class="btn delete"
                                        onclick="return confirm('Delete this doctor?')">
                                    Delete
                                </button>
                            </td>
                        </form>
                    </tr>
                <%
                    }
                %>
                </tbody>
            </table>
        </section>

    </main>
</div>

</body>
</html>
