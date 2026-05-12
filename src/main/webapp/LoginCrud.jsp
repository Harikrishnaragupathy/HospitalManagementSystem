<%@ page import="java.sql.*"%>
<%@ include file="DBConnection.jsp"%>

<%
String RoleID="";
String Pat="";
String Doc="";
String Appo="";
String Rep="";
String Bills="";
String username_ex = (String) session.getAttribute("username");
//================= Login INFO =================
PreparedStatement ps6 = con.prepareStatement(
"SELECT PATIENTS, DOCTORS, APPOINMENTS, BILLING, REPORTS, ROLE_DET FROM LOGINDETAILS WHERE USER_DET = ?"
);

ps6.setString(1, username_ex);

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

String message="";
String msg=request.getParameter("msg");
if("updated".equals(msg)){
message="User Updated Successfully";
}

if("created".equals(msg)){
message="User Created Successfully";
}

if("deleted".equals(msg)){
message="User Deleted Successfully";
}

/* EDIT USER LOAD */

String editId=request.getParameter("editId");

String eUsername="";
String ePassword="";
int eRole=0;
int eDashboard=0;
int ePatients=0;
int eDoctors=0;
int eAppointments=0;
int eBilling=0;
int eReports=0;

if(editId!=null){

PreparedStatement ps=con.prepareStatement(
"SELECT * FROM LOGINDETAILS WHERE ID=?"
);

ps.setInt(1,Integer.parseInt(editId));

ResultSet rs=ps.executeQuery();

if(rs.next()){

eUsername=rs.getString("USER_DET");
ePassword=rs.getString("PASSWORD_DET");
eRole=rs.getInt("ROLE_DET");
eDashboard=rs.getInt("DASHBOARD");
ePatients=rs.getInt("PATIENTS");
eDoctors=rs.getInt("DOCTORS");
eAppointments=rs.getInt("APPOINMENTS");
eBilling=rs.getInt("BILLING");
eReports=rs.getInt("REPORTS");

}

}

try{

String action=request.getParameter("action");

/* ADD USER */

if("add".equals(action))
{

String username=request.getParameter("username");
String password=request.getParameter("password");
String role=request.getParameter("role");
int roleAcesss=0;
int dashboard = 1;
int patients=request.getParameter("patients")!=null?1:0;
int doctors=request.getParameter("doctors")!=null?1:0;
int appointments=request.getParameter("appointments")!=null?1:0;
int billing=request.getParameter("billing")!=null?1:0;
int reports=request.getParameter("reports")!=null?1:0;

PreparedStatement ps=con.prepareStatement(
"INSERT INTO LOGINDETAILS (USER_DET,PASSWORD_DET,ROLE_DET,DASHBOARD,PATIENTS,DOCTORS,APPOINMENTS,BILLING,REPORTS) VALUES (?,?,?,?,?,?,?,?,?)"
);

if(role.equals("Admin")){
	roleAcesss=1;
}else if(role.equals("Doctor")){
	roleAcesss=2;
}else if(role.equals("Receptionist")){
	roleAcesss=3;
}else if(role.equals("Custom")){
	roleAcesss=4;
}

ps.setString(1,username);
ps.setString(2,password);
ps.setInt(3, roleAcesss);
ps.setInt(4,1);
ps.setInt(5,patients);
ps.setInt(6,doctors);
ps.setInt(7,appointments);
ps.setInt(8,billing);
ps.setInt(9,reports);

ps.executeUpdate();

message="User Created Successfully";

}

if("update".equals(action))
{
int id=Integer.parseInt(request.getParameter("id"));
String username=request.getParameter("username");
String password=request.getParameter("password");
String role=request.getParameter("role");
int roleAcesss=0;
if(role.equals("Admin")){
	roleAcesss=1;
}else if(role.equals("Doctor")){
	roleAcesss=2;
}else if(role.equals("Receptionist")){
	roleAcesss=3;
}else if(role.equals("Custom")){
	roleAcesss=4;
}
int dashboard = 1;
int patients=request.getParameter("patients")!=null?1:0;
int doctors=request.getParameter("doctors")!=null?1:0;
int appointments=request.getParameter("appointments")!=null?1:0;
int billing=request.getParameter("billing")!=null?1:0;
int reports=request.getParameter("reports")!=null?1:0;

PreparedStatement ps=con.prepareStatement(
"UPDATE LOGINDETAILS SET USER_DET=?,PASSWORD_DET=?,ROLE_DET=?,DASHBOARD=?,PATIENTS=?,DOCTORS=?,APPOINMENTS=?,BILLING=?,REPORTS=? WHERE ID=?"
);

ps.setString(1,username);
ps.setString(2,password);
ps.setInt(3,roleAcesss);
ps.setInt(4,1);
ps.setInt(5,patients);
ps.setInt(6,doctors);
ps.setInt(7,appointments);
ps.setInt(8,billing);
ps.setInt(9,reports);
ps.setInt(10,id);

ps.executeUpdate();

response.sendRedirect("LoginCrud.jsp?msg=updated"); 
}

/* DELETE USER */

if("delete".equals(action))
{

int id=Integer.parseInt(request.getParameter("id"));

PreparedStatement ps=con.prepareStatement(
"DELETE FROM LOGINDETAILS WHERE ID=?"
);

ps.setInt(1,id);

ps.executeUpdate();

message="User Deleted";

}

}catch(Exception e){

message=e.getMessage();

}

%>


<!DOCTYPE html>
<html>
<head>

<title>User Access Management</title>

<link rel="stylesheet" href="UserCSSFile.css">

</head>

<body>

<div class="container">


<!-- SIDEBAR -->

<aside class="sidebar">

<h1 class="logo">&#127973; HMS</h1>

      <ul>
<li onclick="location.href='Main.jsp'">Dashboard</li>

<% if("1".equals(Pat)) { %>
<li onclick="location.href='patients.jsp'">Patients</li>
<% } %>

<% if("1".equals(Doc)) { %>
<li onclick="location.href='Doctor.jsp'">Doctors</li>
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
<li class="active" >User Control</li>
<% } %>
<li onclick="location.href='AdvanceLogin.jsp'">Logout</li>
</ul>

</aside>


<!-- MAIN CONTENT -->

<main class="main-content">

<header class="billing-header">

<h1>User Login Management</h1>

<p id="msgBox" style="color:green"><%=message%></p>

</header>


<!-- CREATE USER -->

<section class="card">

<h2>Create User</h2>

<form method="post">

<input type="hidden" name="action" value="<%=editId!=null?"update":"add"%>">
<input type="hidden" name="id" value="<%=editId!=null?editId:""%>">


<div class="grid">

<input type="text" name="username" value="<%=eUsername%>" placeholder="Username" required >


<input type="password" name="password" value="<%=ePassword%>" placeholder="Password" required >


<select name="role" id="role" onchange="setPermissions()" required>
<option value="">Select Role</option>
<option value="Admin" <%=eRole==1?"selected":""%>>Admin</option>
<option value="Doctor" <%=eRole==2?"selected":""%>>Doctor</option>
<option value="Receptionist" <%=eRole==3?"selected":""%>>Receptionist</option>
<option value="Custom" <%=eRole==4?"selected":""%>>Custom</option>


</select>

</div>

<br>

<h3>Access Permission</h3>

<div class="permission-box">

<%-- <label class="toggle">
<input type="checkbox" id="dashboard" name="dashboard"
<%= eDashboard==1 ? "checked" : "" %> disabled>
<input type="hidden" name="dashboard" value="1">
<span class="slider"></span>
<span class="label-text">Dashboard</span>
</label> --%>


<label class="toggle">
<input type="checkbox" id="patients" name="patients"
<%= ePatients==1 ? "checked" : "" %>>
<span class="slider"></span>
<span class="label-text">Patients</span>
</label>

<label class="toggle">
<input type="checkbox" id="doctors" name="doctors"
<%= eDoctors==1 ? "checked" : "" %>>
<span class="slider"></span>
<span class="label-text">Doctors</span>
</label>

<label class="toggle">
<input type="checkbox" id="appointments" name="appointments"
<%= eAppointments==1 ? "checked" : "" %>>
<span class="slider"></span>
<span class="label-text">Appointments</span>
</label>

<label class="toggle">
<input type="checkbox" id="billing" name="billing"
<%= eBilling==1 ? "checked" : "" %>>
<span class="slider"></span>
<span class="label-text">Billing</span>
</label>

<label class="toggle">
<input type="checkbox" id="reports" name="reports"
<%= eReports==1 ? "checked" : "" %>>
<span class="slider"></span>
<span class="label-text">Reports</span>
</label>

</div>


<br>

<button type="submit" class="btn">
<%=editId!=null?"Update User":"Create User"%>
</button>

<button type="button" class="btn clear" onclick="location.href='LoginCrud.jsp'">
Clear
</button>

</form>

</section>



<!-- USER LIST -->

<section class="card">

<h2>User List</h2>

<table>

<thead>

<tr>

<th>ID</th>
<th>Username</th>
<th>Password</th>
<th>Role</th>
<th>Dashboard</th>
<th>Patients</th>
<th>Doctors</th>
<th>Appointments</th>
<th>Billing</th>
<th>Reports</th>
<th>Action</th>

</tr>

</thead>

<tbody>

<%

PreparedStatement ps=con.prepareStatement(
"SELECT * FROM LOGINDETAILS"
);

ResultSet rs=ps.executeQuery();

while(rs.next())
{

%>

<tr>

<td><%=rs.getInt("ID")%></td>

<td><%=rs.getString("USER_DET")%></td>

<td><%=rs.getString("PASSWORD_DET")%></td>

<td>
<%
int role = rs.getInt("ROLE_DET");
String roleName = "";

if(role == 1){
    roleName = "Admin";
}else if(role == 2){
    roleName = "Doctor";
}else if(role == 3){
    roleName = "Receptionist";
}else if(role == 4){
    roleName = "Custom";
}

out.print(roleName);
%>
</td>

<td><%= rs.getInt("DASHBOARD") == 1 ? "Access" : "Denied" %></td>

<td><%= rs.getInt("PATIENTS") == 1 ? "Access" : "Denied" %></td>

<td><%= rs.getInt("DOCTORS") == 1 ? "Access" : "Denied" %></td>

<td><%= rs.getInt("APPOINMENTS") == 1 ? "Access" : "Denied" %></td>

<td><%= rs.getInt("BILLING") == 1 ? "Access" : "Denied" %></td>

<td><%= rs.getInt("REPORTS") == 1 ? "Access" : "Denied" %></td>

<td>

<!-- EDIT BUTTON -->

<form method="get" style="display:inline">

<input type="hidden" name="editId" value="<%=rs.getInt("ID")%>">

<button class="btn">Edit</button>

</form>

<!-- DELETE BUTTON -->

<form method="post" style="display:inline">

<input type="hidden" name="id" value="<%=rs.getInt("ID")%>">

<button name="action" value="delete" class="btn delete">

Delete

</button>

</form>

</td>


</tr>

<%

}

%>

</tbody>

</table>

</section>

</main>

</div>



<!-- ROLE BASED PERMISSION SCRIPT -->

<script>

function setPermissions()
{

let role=document.getElementById("role").value;
let patients=document.getElementById("patients");
let doctors=document.getElementById("doctors");
let appointments=document.getElementById("appointments");
let billing=document.getElementById("billing");
let reports=document.getElementById("reports");

/* RESET */

patients.checked=false;
doctors.checked=false;
appointments.checked=false;
billing.checked=false;
reports.checked=false;


/* ADMIN */

if(role=="Admin")
{
patients.checked=true;
doctors.checked=true;
appointments.checked=true;
billing.checked=true;
reports.checked=true;
}


/* DOCTOR */

if(role=="Doctor")
{
patients.checked=true;
appointments.checked=true;
billing.checked=true;
}


/* RECEPTIONIST */

if(role=="Receptionist")
{
patients.checked=true;
appointments.checked=true;
billing.checked=true;
}

}

setTimeout(function(){

var msg=document.getElementById("msgBox");

if(msg){
msg.style.display="none";
}

},5000);

</script>


</body>

</html>
