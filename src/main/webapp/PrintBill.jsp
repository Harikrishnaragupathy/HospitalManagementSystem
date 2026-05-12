<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="DBConnection.jsp" %>

<%
String id = request.getParameter("id");

if(id == null){
    out.println("Invalid Bill ID");
    return;
}

PreparedStatement ps = con.prepareStatement(
    "SELECT * FROM BILLING WHERE BILL_ID=?"
);
ps.setInt(1, Integer.parseInt(id));
ResultSet rs = ps.executeQuery();

if(!rs.next()){
    out.println("Bill Not Found");
    return;
}

/* Fetch Values */
String Name="";
String Doctor_name="";
// ================= HOSPITAL INFO =================
Statement st5 = con.createStatement();
ResultSet rs5 = st5.executeQuery("SELECT NAME FROM PATIENTDETAILS WHERE ID='"+rs.getString("PTNAME")+"'");

if(rs5.next()){
	Name = rs5.getString("NAME");
}
rs5.close();
st5.close();

//================= HOSPITAL INFO =================
Statement st6 = con.createStatement();
ResultSet rs6 = st6.executeQuery("SELECT DOCTOR_NAME FROM DOCTORDETAILS WHERE ID='"+rs.getString("DRNAME")+"'");

if(rs6.next()){
	Doctor_name = rs6.getString("DOCTOR_NAME");
}
rs6.close();
st6.close();

String patient = Name ;
String doctor = Doctor_name;

double consultation = rs.getDouble("DOCTOR_CONSULTATION");
double room = rs.getDouble("ROOM_CHARGES");
double lab = rs.getDouble("LAB_TESTS");
double dressing = rs.getDouble("DRESSING_CHARGES");

double subtotal = rs.getDouble("SUBTOTAL");
double gstPercent = rs.getDouble("GST_PERCENTAGE");
double gstAmount = rs.getDouble("GST_AMOUNT");
double total = rs.getDouble("TOTAL_AMOUNT");

double concessionPerc = rs.getDouble("CONCESSION_PERC");
double concessionAmt = rs.getDouble("CONCESSION_AMT");

double discount = concessionAmt;
if(concessionPerc > 0){
    discount = (subtotal + gstAmount) * concessionPerc / 100;
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Invoice</title>

<style>
body {
    font-family: Arial, sans-serif;
    padding: 40px;
}

.invoice-box {
    max-width: 800px;
    margin: auto;
}

.header {
    display: flex;
    justify-content: space-between;
}

h2 {
    margin: 0;
}

table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 20px;
}

th, td {
    padding: 10px;
    border-bottom: 1px solid #ddd;
}

th {
    text-align: left;
    background: #f5f5f5;
}

.amount {
    text-align: right;
}

.totals {
    margin-top: 20px;
    width: 100%;
}

.totals td {
    padding: 8px;
}

.grand-total {
    font-size: 20px;
    font-weight: bold;
}

.footer {
    margin-top: 60px;
    text-align: right;
}

@media print {
    button {
        display: none;
    }
}
</style>

</head>
<body onload="printAndRedirect()">


<div class="invoice-box">

<div class="header">
    <div>
        <h2>&#127973; City Hospital</h2>
        <p>Salem, Tamil Nadu</p>
        <p>Phone: 9876543210</p>
    </div>

    <div>
        <p><strong>Invoice No:</strong> INV<%= id %></p>
        <p><strong>Date:</strong> <%= rs.getDate("DATE_BILLS") %></p>
    </div>
</div>

<hr>

<p><strong>Patient:</strong> <%= patient %></p>
<p><strong>Doctor:</strong> <%= doctor %></p>

<table>
<tr>
    <th>Description</th>
    <th class="amount">Amount (&#8377;)</th>
</tr>

<% if(consultation > 0){ %>
<tr>
    <td>Doctor Consultation</td>
    <td class="amount"><%= consultation %></td>
</tr>
<% } %>

<% if(room > 0){ %>
<tr>
    <td>Room Charges</td>
    <td class="amount"><%= room %></td>
</tr>
<% } %>

<% if(lab > 0){ %>
<tr>
    <td>Lab Tests</td>
    <td class="amount"><%= lab %></td>
</tr>
<% } %>

<% if(dressing > 0){ %>
<tr>
    <td>Dressing Charges</td>
    <td class="amount"><%= dressing %></td>
</tr>
<% } %>

</table>

<table class="totals">
<tr>
    <td>Subtotal</td>
    <td class="amount">&#8377; <%= subtotal %></td>
</tr>

<tr>
    <td>GST (<%= gstPercent %>%)</td>
    <td class="amount">&#8377; <%= gstAmount %></td>
</tr>

<tr>
    <td>Discount</td>
    <td class="amount">&#8377; <%= discount %></td>
</tr>

<tr class="grand-total">
    <td>Total Amount</td>
    <td class="amount">&#8377; <%= total %></td>
</tr>
</table>

<div class="footer">
    <p>Authorized Signature</p>
    <br><br>
    _______________________
</div>

</div>

<button onclick="window.print()">Print Again</button>

</body>
<script>
function printAndRedirect(){

    // Open Print Dialog
    window.print();

    // After print OR cancel
    window.onafterprint = function(){
        window.location.href = "Biling.jsp";
    };

}
</script>

</html>