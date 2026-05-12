<%@ page import="java.sql.*" %>
<%@ include file="DBConnection.jsp" %>

<%
String id = request.getParameter("id");

if(id == null){
    out.println("Invalid Token");
    return;
}

PreparedStatement ps = con.prepareStatement(
    "SELECT * FROM appointments WHERE ID=?"
);

ps.setInt(1, Integer.parseInt(id));
ResultSet rs = ps.executeQuery();

if(!rs.next()){
    out.println("Appointment Not Found");
    return;
}
String patient = rs.getString("PATIENT_NAME");
String doctor = rs.getString("DOCTORNAME");
String date = rs.getDate("DATE_ADMIT").toString();
String time = rs.getTime("TIME_ADMIT").toString().substring(0,5);

// Simple Token
int token = Integer.parseInt(id);
%>

<html>
<head>
<meta charset="UTF-8">
<title>Token</title>
<style>
body { font-family: Arial; text-align:center; }
.token { font-size:40px; font-weight:bold; }
@media print { button { display:none; } }
</style>
</head>

<body onload="printAndRedirect()">

<h3>&#127973; City Hospital</h3>
<hr>

<div class="token">
TOKEN <%= token %>
</div>

<p>Patient: <%= patient %></p>
<p>Doctor: <%= doctor %></p>
<p>Date: <%= date %></p>
<p>Time: <%= time %></p>

<br>
<button onclick="window.print()">Print Again</button>

<script>
function printAndRedirect(){

    // Open Print Dialog
    window.print();

    // After print or cancel
    window.onafterprint = function(){
        window.location.href = "Appoinments.jsp";
    };

}
</script>


</body>
</html>