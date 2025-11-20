const API_BASE = "http://localhost:5000";
const tableBody = document.getElementById("students-body");
const form = document.getElementById("student-form");
const formTitle = document.getElementById("form-title");
const cancelEditBtn = document.getElementById("cancel-edit");
const resetFormBtn = document.getElementById("reset-form");
const refreshBtn = document.getElementById("refresh-table");
const apiStatusTag = document.getElementById("api-status");
const modal = document.getElementById("confirm-modal");
const confirmDeleteBtn = document.getElementById("confirm-delete");
const cancelDeleteBtn = document.getElementById("cancel-delete");
const rowTemplate = document.getElementById("row-template");

let students = [];
let studentToDelete = null;

const formFields = {
    id: document.getElementById("student-id"),
    name: document.getElementById("name"),
    course: document.getElementById("course"),
    mobile: document.getElementById("mobile"),
    email: document.getElementById("email"),
};

async function request(endpoint, options = {}) {
    try {
        const response = await fetch(`${API_BASE}${endpoint}`, {
            headers: { "Content-Type": "application/json" },
            ...options,
        });
        apiStatusTag.textContent = response.ok ? "Online" : "Error";
        const data = await response.json();
        if (!response.ok || data.success === false) {
            throw new Error(data.message || "Request failed");
        }
        return data;
    } catch (error) {
        apiStatusTag.textContent = "Offline";
        throw error;
    }
}

function renderTable() {
    tableBody.innerHTML = "";
    if (!students.length) {
        const row = document.createElement("tr");
        row.className = "empty-row";
        const cell = document.createElement("td");
        cell.colSpan = 6;
        cell.textContent = "No records yet. Add a student to get started.";
        row.appendChild(cell);
        tableBody.appendChild(row);
        return;
    }

    students.forEach((student) => {
        const row = rowTemplate.content.cloneNode(true);
        const cells = row.querySelectorAll("td");
        cells[0].textContent = student.id;
        cells[1].textContent = student.name;
        cells[2].textContent = student.course;
        cells[3].textContent = student.mobile;
        cells[4].textContent = student.email;

        const editBtn = row.querySelector(".icon-btn.edit");
        const deleteBtn = row.querySelector(".icon-btn.delete");
        editBtn.addEventListener("click", () => populateForm(student));
        deleteBtn.addEventListener("click", () => openDeleteModal(student.id));
        tableBody.appendChild(row);
    });
}

function populateForm(student) {
    formTitle.textContent = `Edit Student (#${student.id})`;
    cancelEditBtn.hidden = false;
    formFields.id.value = student.id;
    formFields.name.value = student.name;
    formFields.course.value = student.course;
    formFields.mobile.value = student.mobile;
    formFields.email.value = student.email;
    formFields.name.focus();
}

function resetForm() {
    form.reset();
    formFields.id.value = "";
    formTitle.textContent = "Add New Student";
    cancelEditBtn.hidden = true;
}

async function loadStudents() {
    try {
        const { data } = await request("/students");
        students = data;
        renderTable();
    } catch (error) {
        alert(`Failed to load students: ${error.message}`);
    }
}

async function saveStudent(event) {
    event.preventDefault();
    const studentPayload = {
        name: formFields.name.value.trim(),
        course: formFields.course.value.trim(),
        mobile: formFields.mobile.value.trim(),
        email: formFields.email.value.trim(),
    };

    if (Object.values(studentPayload).some((value) => value === "")) {
        alert("All fields are required.");
        return;
    }

    const studentId = formFields.id.value;
    try {
        if (studentId) {
            await request(`/students/${studentId}`, {
                method: "PUT",
                body: JSON.stringify(studentPayload),
            });
        } else {
            await request("/students", {
                method: "POST",
                body: JSON.stringify(studentPayload),
            });
        }
        await loadStudents();
        resetForm();
    } catch (error) {
        alert(error.message);
    }
}

function openDeleteModal(id) {
    studentToDelete = id;
    modal.classList.add("show");
    modal.setAttribute("aria-hidden", "false");
}

function closeDeleteModal() {
    studentToDelete = null;
    modal.classList.remove("show");
    modal.setAttribute("aria-hidden", "true");
}

async function confirmDelete() {
    if (!studentToDelete) return;
    try {
        await request(`/students/${studentToDelete}`, { method: "DELETE" });
        await loadStudents();
    } catch (error) {
        alert(error.message);
    } finally {
        closeDeleteModal();
    }
}

cancelEditBtn.addEventListener("click", resetForm);
resetFormBtn.addEventListener("click", resetForm);
refreshBtn.addEventListener("click", loadStudents);
form.addEventListener("submit", saveStudent);
confirmDeleteBtn.addEventListener("click", confirmDelete);
cancelDeleteBtn.addEventListener("click", closeDeleteModal);
modal.addEventListener("click", (event) => {
    if (event.target === modal) {
        closeDeleteModal();
    }
});

document.addEventListener("DOMContentLoaded", loadStudents);
