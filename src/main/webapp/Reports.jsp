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

PreparedStatement ps = null;
ResultSet rs = null;

/* ================= FILTER VALUES ================= */

String patient = request.getParameter("patient");
String doctor = request.getParameter("doctor");
String phone = request.getParameter("phone");

String fromDate = request.getParameter("fromDate");
String toDate = request.getParameter("toDate");

/* ================= QUERY ================= */

String query =
"SELECT b.BILL_ID, b.DATE_BILLS, b.TOTAL_AMOUNT, " +
"p.NAME AS PATIENT_NAME, p.PHONE, " +
"d.DOCTOR_NAME AS DOCTOR_NAME " +
"FROM BILLING b " +
"LEFT JOIN PATIENTDETAILS p ON b.PTNAME = p.ID " +
"LEFT JOIN DOCTORDETAILS d ON b.DRNAME = d.ID " +
"WHERE 1=1 ";

/* ================= FILTERS ================= */

if(patient != null && !patient.trim().equals("")){
    query += " AND LOWER(p.NAME) LIKE LOWER(?)";
}

if(doctor != null && !doctor.trim().equals("")){
    query += " AND LOWER(d.DOCTOR_NAME) LIKE LOWER(?)";
}

if(phone != null && !phone.trim().equals("")){
    query += " AND p.PHONE=?";
}

/* DATE RANGE FILTER */

if(fromDate != null && !fromDate.equals("")){
    query += " AND b.DATE_BILLS >= ?";
}

if(toDate != null && !toDate.equals("")){
    query += " AND b.DATE_BILLS <= ?";
}

query += " ORDER BY b.BILL_ID DESC";

ps = con.prepareStatement(query);

int i = 1;

if(patient != null && !patient.trim().equals("")){
    ps.setString(i++, "%"+patient+"%");
}

if(doctor != null && !doctor.trim().equals("")){
    ps.setString(i++, "%"+doctor+"%");
}

if(phone != null && !phone.trim().equals("")){
    ps.setLong(i++, Long.parseLong(phone));
}

if(fromDate != null && !fromDate.equals("")){
    ps.setDate(i++, java.sql.Date.valueOf(fromDate));
}

if(toDate != null && !toDate.equals("")){
    ps.setDate(i++, java.sql.Date.valueOf(toDate));
}

rs = ps.executeQuery();
%>

<!DOCTYPE html>
<html>
<head>
<title>Billing Reports</title>
<link rel="stylesheet" href="PatientCSSFile.css">
</head>

<body>

<div class="container">

<aside class="sidebar">
<h1 class="logo">&#127973; HMS</h1>

      <ul>
<li onclick="location.href='Main.jsp'">Dashboard</li>

<% if("1".equals(Pat)) { %>
<li onclick="location.href='patients.jsp'" >Patients</li>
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
<li class="active">Reports</li>
<% } %>

<% if("1".equals(RoleID)) { %>
<li onclick="location.href='LoginCrud.jsp'">User Control</li>
<% } %>

<li onclick="location.href='AdvanceLogin.jsp'">Logout</li>

</ul>
</aside>

<main class="main-content">

<header class="billing-header">
<h1>Billing Reports</h1>
<p>Search Billing Records</p>
</header>

<!-- FILTERS -->

<section class="card">

<h2>Search Filters</h2>

<form method="get">

<div class="filter-bar">

<!-- <input type="text" name="patient" placeholder="Patient Name">

<input type="text" name="doctor" placeholder="Doctor Name"> -->

<input type="text" id="patientSearch" name="patient" placeholder="Patient Name" onkeyup="filterTable()">

<input type="text" id="doctorSearch" name="doctor" placeholder="Doctor Name" onkeyup="filterTable()">

<input type="number" name="phone" placeholder="Phone Number">

<label>From</label>
<input type="date" name="fromDate">

<label>To</label>
<input type="date" name="toDate">

<button class="btn">Search</button>

<button type="button"
class="btn delete"
onclick="window.location='Reports.jsp'">
Clear
</button>

</div>

</form>

</section>

<!-- TABLE -->

<section class="card">

<h2>Billing Report</h2>

<!-- <table> -->
<table id="billingTable">
<thead>
<tr>
<th style="background-color: #1abc9c;">Bill No</th>
<th style="background-color: #1abc9c;">Patient</th>
<th style="background-color: #1abc9c;">Doctor</th>
<th style="background-color: #1abc9c;">Phone</th>
<th style="background-color: #1abc9c;">Bill Date</th>
<th style="background-color: #1abc9c;">Amount</th>
</tr>
</thead>

<tbody>

<%
while(rs.next()){
%>

<tr>

<td><%= rs.getString("BILL_ID") %></td>
<td><%= rs.getString("PATIENT_NAME") %></td>
<td><%= rs.getString("DOCTOR_NAME") %></td>
<td><%= rs.getLong("PHONE") %></td>
<td><%= rs.getDate("DATE_BILLS") %></td>
<td><%= rs.getString("TOTAL_AMOUNT") %></td>

</tr>

<%
}

rs.close();
ps.close();
con.close();
%>

</tbody>

</table>

</section>

</main>

</div>
<script>

function filterTable(){

let patientInput = document.getElementById("patientSearch").value.toLowerCase();
let doctorInput = document.getElementById("doctorSearch").value.toLowerCase();

let table = document.getElementById("billingTable");
let tr = table.getElementsByTagName("tr");

for(let i = 1; i < tr.length; i++){

    let patient = tr[i].getElementsByTagName("td")[1];
    let doctor = tr[i].getElementsByTagName("td")[2];

    if(patient && doctor){

        let patientText = patient.textContent.toLowerCase();
        let doctorText = doctor.textContent.toLowerCase();

        if(patientText.includes(patientInput) && doctorText.includes(doctorInput)){
            tr[i].style.display = "";
        }
        else{
            tr[i].style.display = "none";
        }

    }

}

}

</script>

</body>
</html>