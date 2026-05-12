<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="DBConnection.jsp" %>

<%
int totalPatients = 0;
int totalDoctors = 0;
int totalAppointments = 0;
String HospName="";
String HospAddress="";
String Hospnumber="";
String RoleID="";
String Pat="";
String Doc="";
String Appo="";
String Rep="";
String Bills="";
double revenue = 0;
String username = (String) session.getAttribute("username");
if(username == null){
    username = "Admin";
}

try {

    // ================= TOTAL PATIENTS =================
    Statement st1 = con.createStatement();
    ResultSet rs1 = st1.executeQuery("SELECT COUNT(*) FROM PATIENTDETAILS");
    if(rs1.next()){
        totalPatients = rs1.getInt(1);
    }
    rs1.close();
    st1.close();

    // ================= TOTAL DOCTORS =================
    Statement st2 = con.createStatement();
    ResultSet rs2 = st2.executeQuery("SELECT COUNT(*) FROM DOCTORDETAILS");
    if(rs2.next()){
        totalDoctors = rs2.getInt(1);
    }
    rs2.close();
    st2.close();

    // ================= TOTAL APPOINTMENTS =================
    Statement st3 = con.createStatement();
    ResultSet rs3 = st3.executeQuery("SELECT COUNT(*) FROM appointments WHERE TRUNC(DATE_ADMIT) = TRUNC(SYSDATE) ");
    if(rs3.next()){
        totalAppointments = rs3.getInt(1);
    }
    rs3.close();
    st3.close();

    // ================= TOTAL REVENUE =================
    Statement st4 = con.createStatement();
    ResultSet rs4 = st4.executeQuery("select sum(Total_amount) from Billing WHERE TRUNC(DATE_BILLS) = TRUNC(SYSDATE)");
    if(rs4.next()){
        revenue = rs4.getDouble(1);
    }
    rs4.close();
    st4.close();
    
 // ================= HOSPITAL INFO =================
    Statement st5 = con.createStatement();
    ResultSet rs5 = st5.executeQuery("SELECT HOSP_NAME, HOSP_ADDRESS, HOSP_NUMBER FROM info");

    if(rs5.next()){
        HospName = rs5.getString("HOSP_NAME");
        HospAddress = rs5.getString("HOSP_ADDRESS");
        Hospnumber = rs5.getString("HOSP_NUMBER");
    }
    rs5.close();
    st5.close();
    
    
    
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
    
} catch(Exception e){
    out.println("Error: " + e.getMessage());
}
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Hospital Management System</title>
    <link rel="stylesheet" href="Main.css">
</head>
<body>

<div class="container">

    <!-- Sidebar -->
    <aside class="sidebar">
        <h1>&#127973; HMS</h1>
      <ul>
<li class="active">Dashboard</li>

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
<li onclick="location.href='LoginCrud.jsp'">User Control</li>
<% } %>
<li onclick="location.href='AdvanceLogin.jsp'">Logout</li>
</ul>

    </aside>

    <!-- Main Content -->
    <main class="main">

   <header class="dashboard-header">

    <div class="header-left">
        <h2>Dashboard</h2>
    </div>

    <div class="header-center">
        <h1><%= HospName %></h1>
        <p><%= HospAddress %> | Phone: <%= Hospnumber %></p>
    </div>

    <div class="header-right">
        <p id="datetime"></p>
        <p>Welcome, <b><%= username %></b></p>
    </div>

</header>



        <!-- Cards Section -->
        <section class="cards">
            <div class="card">
                <h3>Total Patients</h3>
                <p><%= totalPatients %></p>
            </div>

            <div class="card">
                <h3>Total Doctors</h3>
                <p><%= totalDoctors %></p>
            </div>

            <div class="card">
                <h3>Total Appointments</h3>
                <p><%= totalAppointments %></p>
            </div>

            <div class="card">
                <h3>Total Revenue</h3>
                <p>&#8377; <%= revenue %></p>
            </div>
        </section>
        <!-- Today's Appointments -->
        <section class="table-section">
            <h2>Today's Appointments</h2>
 <br><br>
            <table>
                <tr>
                    <th style="background-color: #1abc9c;">Patient</th>
                    <th style="background-color: #1abc9c;">Doctor</th>
                    <th style="background-color: #1abc9c;">Time</th>
                    <th style="background-color: #1abc9c;">Status</th>
                </tr>

                <%
                try {

                    PreparedStatement psToday = con.prepareStatement(
                       "SELECT PATIENT_NAME,DOCTORNAME,TIME_ADMIT,STATUS FROM appointments WHERE TRUNC(DATE_ADMIT) = TRUNC(SYSDATE) ORDER BY TIME_ADMIT ASC"
                    );

                    ResultSet rsToday = psToday.executeQuery();

                    boolean hasData = false;

                    while(rsToday.next()){
                        hasData = true;
                %>
                <tr>
                    <td><%= rsToday.getString("PATIENT_NAME") %></td>
                    <td><%= rsToday.getString("DOCTORNAME") %></td>
                    <td><%= rsToday.getTime("TIME_ADMIT").toString().substring(0,5) %></td>
                    <td><%= rsToday.getString("STATUS") %></td>
                </tr>
                <%
                    }

                    if(!hasData){
                %>
                <tr>
                    <td colspan="4" style="text-align:center;">No Appointments Today</td>
                </tr>
                <%
                    }

                    rsToday.close();
                    psToday.close();

                } catch(Exception e){
                    out.println("<tr><td colspan='4'>Error loading appointments</td></tr>");
                }
                %>

            </table>
        </section>

    </main>
</div>

<script>
function updateDateTime(){
    const now = new Date();

    const options = {
        weekday: 'long',
        year: 'numeric',
        month: 'long',
        day: 'numeric'
    };

    const date = now.toLocaleDateString('en-IN', options);
    const time = now.toLocaleTimeString('en-IN');

    document.getElementById("datetime").innerHTML =
        "📅 " + date + " | ⏰ " + time;
}

setInterval(updateDateTime,1000);
updateDateTime();
</script>

</body>
</html>