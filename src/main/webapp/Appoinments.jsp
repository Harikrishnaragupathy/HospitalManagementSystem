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
/* ================= INSERT ================= */
String action = request.getParameter("action");

if("add".equals(action)){

    String patient = request.getParameter("patientName");
    String doctor = request.getParameter("doctorName");
    String dateStr = request.getParameter("appointmentDate");
    String timeStr = request.getParameter("appointmentTime");
    String status = request.getParameter("status");

    if(patient != null && doctor != null &&
       dateStr != null && timeStr != null &&
       !dateStr.isEmpty() && !timeStr.isEmpty()){

        PreparedStatement ps = con.prepareStatement(
            "INSERT INTO appointments(PATIENT_NAME, DOCTORNAME, DATE_ADMIT, TIME_ADMIT, STATUS) VALUES(?,?,?,?,?)"
        );

        ps.setString(1, patient);
        ps.setString(2, doctor);
        ps.setDate(3, java.sql.Date.valueOf(dateStr));

        String dateTime = dateStr + " " + timeStr + ":00";
        ps.setTimestamp(4, java.sql.Timestamp.valueOf(dateTime));

        ps.setString(5, status);
        ps.executeUpdate();
        ps.close();
        Statement idSt = con.createStatement();
        ResultSet idRs = idSt.executeQuery("SELECT MAX(ID) FROM appointments");

        int newId = 0;
        if(idRs.next()){
            newId = idRs.getInt(1);
        }

        idRs.close();
        idSt.close();

        // Redirect to Token.jsp
        response.sendRedirect("Token.jsp?id=" + newId);
        return;
    }
}

/* ================= DELETE ================= */
String deleteId = request.getParameter("deleteId");

if(deleteId != null){
    PreparedStatement ps = con.prepareStatement(
        "DELETE FROM appointments WHERE id=?"
    );
    ps.setInt(1, Integer.parseInt(deleteId));
    ps.executeUpdate();
    ps.close();
}

/* ================= UPDATE ================= */
String updateId = request.getParameter("updateId");

if(updateId != null){

    String patient = request.getParameter("patientName");
    String doctor = request.getParameter("doctorName");
    String dateStr = request.getParameter("appointmentDate");
    String timeStr = request.getParameter("appointmentTime");
    String status = request.getParameter("status");

    if(dateStr != null && timeStr != null &&
       !dateStr.isEmpty() && !timeStr.isEmpty()){

        PreparedStatement ps = con.prepareStatement(
            "UPDATE appointments SET PATIENT_NAME=?, DOCTORNAME=?, DATE_ADMIT=?, TIME_ADMIT=?, STATUS=? WHERE ID=?"
        );

        ps.setString(1, patient);
        ps.setString(2, doctor);
        ps.setDate(3, java.sql.Date.valueOf(dateStr));

        String dateTime = dateStr + " " + timeStr + ":00";
        ps.setTimestamp(4, java.sql.Timestamp.valueOf(dateTime));

        ps.setString(5, status);
        ps.setInt(6, Integer.parseInt(updateId));

        ps.executeUpdate();
        ps.close();
    }
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Hospital Appointments</title>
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
<li class="active">Appointments</li>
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

    <main class="main-content">

        <header class="billing-header">
            <h1>Appointment Management</h1>
        </header>

        <!-- ================= ADD APPOINTMENT ================= -->
        <section class="card">
            <h2>Book New Appointment</h2>

            <form method="post">
                <input type="hidden" name="action" value="add">

                <div class="grid">
                  <!--   <input type="text" name="patientName" placeholder="Patient Name" required> -->
                     <select name="patientName" required>
                        <option value="">Select Patient</option>
                        <%
                            Statement PASt = con.createStatement();
                            ResultSet PARs = PASt.executeQuery("SELECT NAME FROM PATIENTDETAILS");
                            while(PARs.next()){
                        %>
                            <option value="<%= PARs.getString("NAME") %>">
                                <%= PARs.getString("NAME") %>
                            </option>
                        <%
                            }
                            PARs.close();
                            PASt.close();
                        %>
                    </select>
                    <select name="doctorName" required>
                        <option value="">Select Doctor</option>
                        <%
                            Statement docSt = con.createStatement();
                            ResultSet docRs = docSt.executeQuery("SELECT DOCTOR_NAME FROM DOCTORDETAILS");
                            while(docRs.next()){
                        %>
                            <option value="<%= docRs.getString("DOCTOR_NAME") %>">
                                <%= docRs.getString("DOCTOR_NAME") %>
                            </option>
                        <%
                            }
                            docRs.close();
                            docSt.close();
                        %>
                    </select>

                    <input type="date" name="appointmentDate" required>
                    <input type="time" name="appointmentTime" required>

                    <select name="status" required>
                        <option value="">Select Status</option>
                        <option>Scheduled</option>
                        <option>Completed</option>
                        <option>Cancelled</option>
                    </select>
                </div>

                <button class="btn">Book Appointment</button>
            </form>
        </section>

        <!-- ================= APPOINTMENT LIST ================= -->
        <section class="card">
            <h2>Appointment List</h2>

            <!-- FILTER + SORT BAR -->
            <div class="filter-bar">

                <input type="text"
                       id="searchInput"
                       placeholder="Search Patient... and Search Doctor Use '$'.... 'Eg: $Doctor name'"
                       onkeyup="applyFilters()">

                <select id="statusFilter"
                        onchange="applyFilters()">
                    <option value="">All Status</option>
                    <option value="Scheduled">Scheduled</option>
                    <option value="Completed">Completed</option>
                    <option value="Cancelled">Cancelled</option>
                </select>

                <!-- From Date -->
               &nbsp; From Date: <input type="date"
                       id="fromDate"
                       onchange="applyFilters()">

                <!-- To Date -->
               &nbsp; To date: <input type="date"
                       id="toDate"
                       onchange="applyFilters()">

                <!-- From Time -->
               &nbsp; From Time: <input type="time"
                       id="fromTime"
                       onchange="applyFilters()">

                <!-- To Time -->
              &nbsp; To Time: <input type="time"
                       id="toTime"
                       onchange="applyFilters()">

                &nbsp; <select id="sortOption"
                        onchange="sortAppointments()">
                    <option value="">Sort By</option>
                    <option value="dateAsc">Date ASC</option>
                    <option value="dateDesc">Date DESC</option>
                    <option value="timeAsc">Time ASC</option>
                    <option value="timeDesc">Time DESC</option>
                </select>
					<!-- Clear -->
					&nbsp;
					<button type="button" class="btn delete" onclick="clearFilters()">
						Clear</button>
				</div>
          <br>
            <table>
                <thead>
                    <tr>
                        <th style="background-color: #1abc9c;">Patient</th>
                        <th style="background-color: #1abc9c;">Doctor</th>
                        <th style="background-color: #1abc9c;">Date</th>
                        <th style="background-color: #1abc9c;">Time</th>
                        <th style="background-color: #1abc9c;">Status</th>
                        <th style="background-color: #1abc9c;">Action</th>
                    </tr>
                </thead>

                <tbody id="appointmentTable">

                <%
                    Statement st = con.createStatement();
                    ResultSet rs = st.executeQuery("SELECT * FROM appointments ORDER BY id DESC");

                    while(rs.next()){
                %>

                <tr>
                <form method="post">

                    <td>
                        <input type="text"
                               name="patientName"
                               value="<%=rs.getString("PATIENT_NAME")%>" required>
                    </td>

                    <td>
                        <select name="doctorName" required>
                            <%
                                Statement docSt2 = con.createStatement();
                                ResultSet docRs2 = docSt2.executeQuery("SELECT DOCTOR_NAME FROM DOCTORDETAILS");
                                String currentDoctor = rs.getString("DOCTORNAME");

                                while(docRs2.next()){
                                    String docName = docRs2.getString("DOCTOR_NAME");
                            %>
                            <option value="<%=docName%>"
                                <%= docName.equals(currentDoctor) ? "selected" : "" %>>
                                <%=docName%>
                            </option>
                            <%
                                }
                                docRs2.close();
                                docSt2.close();
                            %>
                        </select>
                    </td>

                    <td>
                        <input type="date"
                               name="appointmentDate"
                               value="<%=rs.getDate("DATE_ADMIT")%>" required>
                    </td>

                    <td>
                        <input type="time"
                               name="appointmentTime"
                               value="<%=rs.getTime("TIME_ADMIT").toString().substring(0,5)%>" required>
                    </td>

                    <td>
                        <select name="status">
                            <option <%=rs.getString("STATUS").equals("Scheduled")?"selected":""%>>Scheduled</option>
                            <option <%=rs.getString("STATUS").equals("Completed")?"selected":""%>>Completed</option>
                            <option <%=rs.getString("STATUS").equals("Cancelled")?"selected":""%>>Cancelled</option>
                        </select>
                    </td>

                    <td>
                        <input type="hidden" name="updateId" value="<%= rs.getInt("ID") %>">
                        <button type="submit" class="btn">Update</button>
                </form>

                        <form method="post" style="display:inline;">
                            <input type="hidden" name="deleteId"
                                   value="<%= rs.getInt("ID") %>">
                            <button type="submit"
                                    class="btn delete"
                                    onclick="return confirm('Delete this appointment?')">
                                Delete
                            </button>
                        </form>
                    </td>

                </tr>

                <%
                    }
                    rs.close();
                    st.close();
                %>

                </tbody>
            </table>
        </section>

    </main>
</div>

<script>
function applyFilters() {

    let searchValue = document.getElementById("searchInput").value.toLowerCase().trim();
    let statusValue = document.getElementById("statusFilter").value.toLowerCase();

    let fromDate = document.getElementById("fromDate").value;
    let toDate = document.getElementById("toDate").value;

    let fromTime = document.getElementById("fromTime").value;
    let toTime = document.getElementById("toTime").value;

    let rows = document.querySelectorAll("#appointmentTable tr");

    rows.forEach(function(row) {

        let patientInput = row.querySelector("input[name='patientName']");
        let statusSelect = row.querySelector("select[name='status']");
        let doctorSelect = row.querySelector("select[name='doctorName']");
        let dateInput = row.querySelector("input[name='appointmentDate']");
        let timeInput = row.querySelector("input[name='appointmentTime']");

        if (patientInput && statusSelect && doctorSelect && dateInput && timeInput) {

            let patientName = patientInput.value.toLowerCase();
            let doctorName = doctorSelect.value.toLowerCase();
            let statusText = statusSelect.value.toLowerCase();
            let rowDate = dateInput.value;
            let rowTime = timeInput.value;

            let matchesSearch = true;

            // 🔥 Check if search starts with $
            if (searchValue.startsWith("$")) {

                let doctorSearch = searchValue.substring(1); // remove $
                matchesSearch = doctorName.includes(doctorSearch);

            } else {

                matchesSearch = patientName.includes(searchValue);
            }

            let matchesStatus = statusValue === "" || statusText === statusValue;

            let matchesDate =
                (!fromDate || rowDate >= fromDate) &&
                (!toDate || rowDate <= toDate);

            let matchesTime =
                (!fromTime || rowTime >= fromTime) &&
                (!toTime || rowTime <= toTime);

            row.style.display =
                (matchesSearch &&
                 matchesStatus &&
                 matchesDate &&
                 matchesTime)
                ? "" : "none";
        }
    });
}



function clearFilters() {
    document.getElementById("searchInput").value = "";
    document.getElementById("statusFilter").value = "";
    document.getElementById("fromDate").value = "";
    document.getElementById("toDate").value = "";
    document.getElementById("fromTime").value = "";
    document.getElementById("toTime").value = "";
    document.getElementById("sortOption").value = "";
    applyFilters();
}

function sortAppointments() {

    let table = document.getElementById("appointmentTable");
    let rows = Array.from(table.querySelectorAll("tr"));
    let sortValue = document.getElementById("sortOption").value;

    rows.sort(function(a, b) {

        let dateA = a.querySelector("input[name='appointmentDate']").value;
        let dateB = b.querySelector("input[name='appointmentDate']").value;

        let timeA = a.querySelector("input[name='appointmentTime']").value;
        let timeB = b.querySelector("input[name='appointmentTime']").value;

        if (sortValue === "dateAsc") return new Date(dateA) - new Date(dateB);
        if (sortValue === "dateDesc") return new Date(dateB) - new Date(dateA);
        if (sortValue === "timeAsc") return timeA.localeCompare(timeB);
        if (sortValue === "timeDesc") return timeB.localeCompare(timeA);

        return 0;
    });

    rows.forEach(row => table.appendChild(row));
    applyFilters();
}
</script>

</body>
</html>
