import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider, useAuth } from './context/AuthContext';
import NavLayout from './components/layout/NavLayout';
import Home from './pages/Home';
import Login from './pages/auth/Login';
import Register from './pages/auth/Register';
import SearchResults from './pages/SearchResults';
import HouseDetails from './pages/HouseDetails';
import OwnerDashboard from './pages/dashboard/OwnerDashboard';
import TenantDashboard from './pages/dashboard/TenantDashboard';
import PostHouse from './pages/dashboard/PostHouse';
import NeedHouse from './pages/dashboard/NeedHouse';
import About from './pages/About';
import Contact from './pages/Contact';
import AdminPanel from './pages/dashboard/AdminPanel';
import PrivacyPolicy from './pages/PrivacyPolicy';
import TermsConditions from './pages/TermsConditions';
import ProfilePage from './pages/dashboard/Profile';

function ProtectedRoute({ children, role }: { children: React.ReactNode; role?: string }) {
  const { user, profile, loading } = useAuth();

  if (loading) return <div className="flex items-center justify-center h-screen">লোডিং...</div>;
  if (!user) return <Navigate to="/login" />;
  if (role && profile?.user_type !== role) return <Navigate to="/" />;

  return <>{children}</>;
}

export default function App() {
  return (
    <Router>
      <AuthProvider>
        <NavLayout>
          <Routes>
            <Route path="/" element={<Home />} />
            <Route path="/login" element={<Login />} />
            <Route path="/register" element={<Register />} />
            <Route path="/search" element={<SearchResults />} />
            <Route path="/post/:id" element={<HouseDetails />} />
            <Route path="/about" element={<About />} />
            <Route path="/contact" element={<Contact />} />
            <Route path="/privacy" element={<PrivacyPolicy />} />
            <Route path="/terms" element={<TermsConditions />} />
            <Route path="/profile" element={
              <ProtectedRoute><ProfilePage /></ProtectedRoute>
            } />
            
            {/* Owner Routes */}
            <Route path="/owner/dashboard" element={
              <ProtectedRoute role="owner"><OwnerDashboard /></ProtectedRoute>
            } />
            <Route path="/owner/post" element={
              <ProtectedRoute role="owner"><PostHouse /></ProtectedRoute>
            } />
            <Route path="/owner/edit/:id" element={
              <ProtectedRoute role="owner"><PostHouse /></ProtectedRoute>
            } />

            {/* Tenant Routes */}
            <Route path="/tenant/dashboard" element={
              <ProtectedRoute role="tenant"><TenantDashboard /></ProtectedRoute>
            } />
            <Route path="/tenant/need-house" element={
              <ProtectedRoute role="tenant"><NeedHouse /></ProtectedRoute>
            } />
            <Route path="/admin" element={
              <ProtectedRoute role="admin"><AdminPanel /></ProtectedRoute>
            } />

            <Route path="*" element={<div className="text-center py-20 text-2xl">৪’০৪ - পৃষ্ঠাটি পাওয়া যায়নি</div>} />
          </Routes>
        </NavLayout>
      </AuthProvider>
    </Router>
  );
}
