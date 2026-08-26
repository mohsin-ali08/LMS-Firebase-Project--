import React from "react";
import { Navigate, useLocation } from "react-router-dom";
import { useAuth } from "./AuthContext";
import { Spin } from "antd";

// Guards /dashboard/* — requires an authenticated admin session.
export function AdminRoute({ children }) {
  const { session, profile, loading } = useAuth();
  const location = useLocation();

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <Spin size="large" />
      </div>
    );
  }

  if (!session) {
    return <Navigate to="/" replace state={{ from: location }} />;
  }

  if (profile?.type !== "admin") {
    return <Navigate to="/student-dashboard" replace />;
  }

  return children;
}

// Guards /student-dashboard — requires an authenticated student session.
export function StudentRoute({ children }) {
  const { session, profile, loading } = useAuth();
  const location = useLocation();

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <Spin size="large" />
      </div>
    );
  }

  if (!session) {
    return <Navigate to="/" replace state={{ from: location }} />;
  }

  if (profile?.type !== "student") {
    return <Navigate to="/dashboard" replace />;
  }

  return children;
}
