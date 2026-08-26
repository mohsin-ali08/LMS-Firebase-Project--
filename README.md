# LMS — Learning Management System

[![React](https://img.shields.io/badge/React-18-61DAFB?logo=react&logoColor=white)](https://react.dev)
[![Supabase](https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com)
[![Tailwind CSS](https://img.shields.io/badge/Styling-Tailwind-38B2AC?logo=tailwindcss&logoColor=white)](https://tailwindcss.com)
[![Vercel](https://img.shields.io/badge/Deployed-Vercel-000000?logo=vercel&logoColor=white)](https://vercel.com)

A modern, role-based **Learning Management System** where **Students**, **Teachers**, and **Admins** can register, manage courses, track results, and collaborate — all backed by a real-time **Supabase** database.

> Built with React + Vite-style tooling (Create React App), styled with Tailwind CSS and Ant Design, and deployed on Vercel.

---

## Features

- **Role-based access** — separate experiences for Students, Teachers, and Admins.
- **Authentication** — secure sign-up / login powered by Supabase Auth.
- **Student Dashboard** — register for courses and view academic results.
- **Teacher Dashboard** — manage courses and student registrations.
- **Admin Panel** — oversee users, courses, and platform activity.
- **Protected Routes** — authenticated, guarded navigation across the app.
- **Responsive UI** — clean layout that works on desktop and mobile.

---

## Tech Stack

| Layer        | Technology                              |
| ------------ | --------------------------------------- |
| Frontend     | React 18, React Router DOM              |
| Styling      | Tailwind CSS, Ant Design, Heroicons     |
| Forms        | React Hook Form, React Icons            |
| Backend      | Supabase (Postgres + Auth)              |
| Build        | Create React App (`react-scripts`)      |
| Deployment   | Vercel                                  |

---

## Project Structure

```
src/
├── approuter/        # App routing & navigation
├── components/       # Reusable UI (Sidebar, HamburgerMenu, etc.)
├── config/           # App configuration
├── dashboard/        # Dashboard layouts
├── pages/            # Landing, Home, Signup
├── Student/          # Student features (registration, results)
├── Teacher/          # Teacher features
├── AuthContext.jsx   # Global authentication state
├── ProtectedRoute.jsx# Route guard for authenticated users
├── supabaseClient.js # Supabase client setup
└── theme/            # UI theming
```

---

## Getting Started

### Prerequisites

- [Node.js](https://nodejs.org) 18 or newer
- A [Supabase](https://supabase.com) project

### Installation

```bash
# Clone the repository
git clone https://github.com/mohsin-ali08/LMS-Firebase-Project--.git
cd LMS-Firebase-Project--

# Install dependencies
npm install

# Create environment variables
cp .env.example .env
```

Add the following to your `.env` file:

```env
REACT_APP_SUPABASE_URL=your_supabase_project_url
REACT_APP_SUPABASE_ANON_KEY=your_supabase_anon_key
```

### Run the app

```bash
npm start
```

The app will be available at [http://localhost:3000](http://localhost:3000).

### Build for production

```bash
npm run build
```

The optimized output is generated in the `build/` folder.

---

## Deployment

This project is configured for **Vercel**. On Vercel, set the same environment
variables (`REACT_APP_SUPABASE_URL` and `REACT_APP_SUPABASE_ANON_KEY`) under
**Project → Settings → Environment Variables**, then deploy:

```bash
npx vercel --prod
```

---

## Environment Variables

| Variable                      | Description                |
| ----------------------------- | -------------------------- |
| `REACT_APP_SUPABASE_URL`      | Supabase project URL       |
| `REACT_APP_SUPABASE_ANON_KEY` | Supabase public anon key   |

---

## License

This project is intended for educational and demonstration purposes.
