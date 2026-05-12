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
/* ================= DELETE ================= */
String deleteId = request.getParameter("deleteId");

if(deleteId != null){
    PreparedStatement ps = con.prepareStatement(
        "DELETE FROM PATIENTDETAILS WHERE ID=?"
    );
    ps.setInt(1,Integer.parseInt(deleteId));
    ps.executeUpdate();
    ps.close();
}

/* ================= UPDATE ================= */
String updateId = request.getParameter("updateId");

if(updateId != null){

    PreparedStatement ps = con.prepareStatement(
        "UPDATE PATIENTDETAILS SET NAME=?,AGE=?,GENDER=?,PHONE=?,ADDRESS=? WHERE ID=?"
    );

    ps.setString(1,request.getParameter("editName"));
    ps.setInt(2,Integer.parseInt(request.getParameter("editAge")));
    ps.setString(3,request.getParameter("editGender"));
    ps.setLong(4,Long.parseLong(request.getParameter("editPhone")));
    ps.setString(5,request.getParameter("editAddress"));
    ps.setInt(6,Integer.parseInt(updateId));

    ps.executeUpdate();
    ps.close();
}

/* ================= INSERT ================= */
String name=request.getParameter("patientName");

if(name!=null){

    PreparedStatement ps = con.prepareStatement(
        "INSERT INTO PATIENTDETAILS(NAME,AGE,GENDER,PHONE,ADDRESS) VALUES(?,?,?,?,?)"
    );

    ps.setString(1,name);
    ps.setInt(2,Integer.parseInt(request.getParameter("patientAge")));
    ps.setString(3,request.getParameter("patientGender"));
    ps.setLong(4,Long.parseLong(request.getParameter("patientPhone")));
    ps.setString(5,request.getParameter("patientAddress"));

    ps.executeUpdate();
    ps.close();
}
%>

<!DOCTYPE html>
<html>
<head>

<title>Patient Management</title>
<link rel="stylesheet" href="PatientCSSFile.css">

</head>

<body>

<div class="container">

<!-- ================= SIDEBAR ================= -->
<aside class="sidebar">

<h1 class="logo">&#127973; HMS</h1>

<ul>
<li onclick="location.href='Main.jsp'">Dashboard</li>

<% if("1".equals(Pat)) { %>
<li class="active">Patients</li>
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
<li onclick="location.href='LoginCrud.jsp'">User Control</li>
<% } %>

<li onclick="location.href='AdvanceLogin.jsp'">Logout</li>

</ul>

</aside>


<!-- ================= MAIN CONTENT ================= -->
<main class="main-content">

<header class="billing-header">
<h1>Patient Management</h1>
</header>


<!-- ================= ADD PATIENT ================= -->
<section class="card">

<h2>Add New Patient</h2>

<form method="post">

<div class="grid">

<input type="text"
name="patientName"
placeholder="Name"
required>

<input type="number"
name="patientAge"
placeholder="Age"
required>

<select name="patientGender" required>

<option value="">Gender</option>
<option value="M">Male</option>
<option value="F">Female</option>
<option value="O">Other</option>

</select>

<input type="number"
name="patientPhone"
placeholder="Phone"
required>

<input type="text"
name="patientAddress"
placeholder="Address"
required>

</div>

<br>

<button type="submit" class="btn">
Add Patient
</button>

</form>

</section>


<!-- ================= PATIENT TABLE ================= -->
<section class="card">

<h2>Patient List</h2>

<input type="text"
id="searchInput"
placeholder="Search Patient..."
onkeyup="searchPatient()">

<table>

<thead >

<tr>
<th  style="background-color: #1abc9c;">Name</th>
<th  style="background-color: #1abc9c;">Age</th>
<th  style="background-color: #1abc9c;">Gender</th>
<th  style="background-color: #1abc9c;">Phone</th>
<th  style="background-color: #1abc9c;">Address</th>
<th  style="background-color: #1abc9c;">Action</th>
</tr>

</thead>

<tbody>

<%

Statement stmt=con.createStatement();

ResultSet rs=stmt.executeQuery(
"SELECT * FROM PATIENTDETAILS ORDER BY ID DESC"
);

while(rs.next()){

%>

<tr>

<form method="post">

<td>
<input type="text"
name="editName"
value="<%=rs.getString("NAME")%>">
</td>

<td>
<input type="number"
name="editAge"
value="<%=rs.getInt("AGE")%>">
</td>

<td>
<input type="text"
name="editGender"
value="<%=rs.getString("GENDER")%>">
</td>

<td>
<input type="number"
name="editPhone"
value="<%=rs.getLong("PHONE")%>">
</td>

<td>
<input type="text"
name="editAddress"
value="<%=rs.getString("ADDRESS")%>">
</td>

<td>

<button
type="submit"
name="updateId"
value="<%=rs.getInt("ID")%>"
class="btn">
Update
</button>

<button
type="submit"
name="deleteId"
value="<%=rs.getInt("ID")%>"
class="btn delete"
onclick="return confirm('Delete this patient?')">
Delete
</button>

</td>

</form>

</tr>

<%
}

rs.close();
stmt.close();
con.close();
%>

</tbody>

</table>

</section>

</main>

</div>


<!-- ================= SEARCH SCRIPT ================= -->

<script>

function searchPatient(){

let input = document.getElementById("searchInput").value.toLowerCase();
let rows = document.querySelectorAll("table tbody tr");

rows.forEach(function(row){

let cols = row.querySelectorAll("input");
let rowText = "";

cols.forEach(function(col){
rowText += col.value.toLowerCase() + " ";
});

if(rowText.includes(input)){
row.style.display = "";
}else{
row.style.display = "none";
}

});

}

</script>

</body>
</html>
