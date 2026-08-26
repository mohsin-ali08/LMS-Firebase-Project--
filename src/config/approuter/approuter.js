import { BrowserRouter, Route, Routes } from "react-router-dom";
import Home from "../../pages/home";
import Signup from "../../pages/signup";
import Dashboard from "../../dashboard/Dashboard";
import StudentDashboard from "../../dashboard/Student/StudentDashboard";
import { AuthProvider } from "../AuthContext";
import { AdminRoute, StudentRoute } from "../ProtectedRoute";

export function AppRouter() {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/" element={<Home />} />
          <Route path="/signup" element={<Signup />} />
          <Route
            path="/dashboard/*"
            element={
              <AdminRoute>
                <Dashboard />
              </AdminRoute>
            }
          />
          <Route
            path="/student-dashboard"
            element={
              <StudentRoute>
                <StudentDashboard />
              </StudentRoute>
            }
          />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
}
