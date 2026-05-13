# ToLet4Zila (সিলেট বিভাগের বাসা ভাড়া প্ল্যাটফর্ম)

A professional, modern, and production-ready house rental platform dedicated to the 4 districts of Sylhet Division: Sylhet, Habiganj, Moulvibazar, and Sunamganj.

## 🚀 Tech Stack
- **Frontend:** React + Vite + TypeScript
- **Styling:** Tailwind CSS + Framer Motion (Modern Premium Design)
- **Backend/Database:** Supabase (PostgreSQL)
- **Auth:** Supabase Auth (Mobile + 6 Digit Password logic)
- **Icons:** Lucide React

## 🛠️ Setup Instructions

### 1. Supabase Project Setup
1. Create a new project on [Supabase](https://supabase.com/).
2. Run the SQL schema provided in `supabase-schema.sql` in the **SQL Editor** of your Supabase dashboard.
3. **Authentication Setup:**
   - Go to **Authentication > Providers**.
   - Ensure **Email** is enabled (we use a custom phone@tolet4zila.com email bypass for mobile login).
   - Disable "Confirm Email" if you want instant registration.
4. **Storage Setup:**
   - Go to **Storage**.
   - Create a new bucket named `images`.
   - Set it to **Public**.
   - Add a policy to allow authenticated users to upload to `house-images/{auth.uid}/*`.

### 2. Environment Variables
Create a `.env` file (or set in AI Studio Secrets) with the following:
```env
VITE_SUPABASE_URL=your_supabase_url
VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
```

### 3. Deployment
- **Frontend:** Can be deployed to Vercel/Netlify. Ensure the environment variables are set.
- **Backend:** Supabase handles the database and storage on their free tier.

## ✨ Features
- **Modern UI:** Glassmorphism, smooth animations, and mobile-first design.
- **Dual User Types:** Separate dashboards for Owners and Tenants.
- **Search & Filters:** Advanced filtering by District, Upazila, Budget, and House Type.
- **Property Management:** Owners can post, edit, delete, and mark houses as rented.
- **Tenant Requests:** Tenants can post their specific house requirements.
- **Bengali Support:** The UI is localized in Bengali for better accessibility in Bangladesh.

## 👨‍💻 Developer
**Developer Name:** Mofassir Ahmed
**Mobile:** 01868775577
**Email:** anikvaii700@gmail.com
**Address:** হবিগঞ্জ পোদ্দার বাড়ি
