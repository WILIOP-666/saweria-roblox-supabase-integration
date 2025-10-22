# Frontend Guideline Document

This document outlines the frontend setup, architecture, and best practices for the Saweria-Roblox-Supabase integration project’s web interface (e.g., an admin dashboard). It’s written in everyday language so anyone—technical or not—can understand how the frontend is organized and why things are done a certain way.

## 1. Frontend Architecture

**Framework and Language**
- Next.js 14 (App Router) with React and TypeScript.  
- Leverages Next.js Server Components for data loading and Client Components for interactive UI.

**UI Libraries and Styling**
- shadcn/ui: a set of accessible, unstyled React primitives.  
- Tailwind CSS: utility-first CSS framework for rapid styling.  
- Framer Motion: smooth, declarative animations.

**Tooling**
- ESLint and Prettier for code consistency and formatting.  
- TypeScript for type safety, reducing runtime errors.

**Scalability, Maintainability, Performance**
- Modular folder structure (features and shared components) keeps code organized as the app grows.  
- Server Components minimize client bundle size and speed up load times.  
- Automatic code splitting by Next.js ensures only the code needed for each page is downloaded.  
- A centralized theme and component library (shadcn/ui + Tailwind) makes consistent updates easy.

## 2. Design Principles

1. **Usability**  
   - Clear, simple flows—users always know where they are and what to do next.  
   - Consistent UI patterns (buttons, forms, navigation) across pages.

2. **Accessibility**  
   - Semantic HTML (`<button>`, `<nav>`, `<header>`).  
   - ARIA attributes and focus management for keyboard navigation.  
   - Color contrast ratios that meet WCAG AA standards.

3. **Responsiveness**  
   - Mobile-first breakpoints (`sm`, `md`, `lg`, `xl`) in Tailwind.  
   - Flexible layouts using CSS Grid and Flexbox via utility classes.

4. **Clarity and Consistency**  
   - A single design system (Tailwind + theme config) prevents “style drift.”  
   - shadcn/ui components ensure unstyled building blocks that we theme uniformly.

5. **Performance-First**  
   - Lazy-load heavy components.  
   - Optimize images with `next/image`.  
   - Minimize third-party scripts.

## 3. Styling and Theming

### Approach and Methodology
- Utility-first styling with Tailwind CSS—no custom CSS files by default.  
- For one-off overrides or complex layouts, small CSS modules or BEM naming can be used alongside Tailwind.

### Theming
- Defined in `tailwind.config.ts` under the `theme.extend` section.  
- Supports light and dark modes via CSS variables and the `dark:` prefix.  
- Toggle theme with a React Context provider (`ThemeContext`) and `useEffect` to persist user choice.

### Visual Style
- Modern flat design with subtle glassmorphic accents on modals and cards (semi-transparent backgrounds, soft shadows).  
- Clean, minimal animations courtesy of Framer Motion.

### Color Palette
- Primary: Indigo 600 (#4F46E5)  
- Secondary: Emerald 500 (#10B981)  
- Accent: Rose 500 (#F43F5E)  
- Success: Green 500 (#22C55E)  
- Warning: Amber 500 (#F59E0B)  
- Danger: Red 500 (#EF4444)  
- Background: Gray 50 (#F9FAFB)  
- Surface (cards, panels): White (#FFFFFF)  
- Text Primary: Gray 900 (#111827)  
- Text Secondary: Gray 600 (#4B5563)

### Typography
- Font family: Inter, with a fallback to system‐ui for fast loading.  
- Font weights: 400 (regular), 500 (medium), 700 (bold).

## 4. Component Structure

- **Feature-based directories**: group related components under `components/{feature}`.  
- **Atomic design**: optional subfolders `atoms/`, `molecules/`, `organisms/` for very large codebases.  
- **Reusability**: components are driven by props and composition, avoiding duplicated logic.  
- **UI Kit**: wrap shadcn/ui primitives in our own `components/ui/` folder to apply project-wide styles and defaults.

Benefits:
- Easy to find and update components.  
- Isolation of concerns—changing one component won’t affect unrelated parts of the app.  
- Faster onboarding for new developers.

## 5. State Management

- **Server Components** handle initial data fetching via Next.js’s `fetch` in Server Actions or `getServerSideProps` / `getStaticProps`.  
- **Client Components** manage interactive state with React’s `useState` and `useEffect`.  
- **Global State** (theme, user preferences) via React Context API.  
- **Data Caching**: for more advanced needs, integrate SWR or React Query to handle caching, revalidation, and background updates.

## 6. Routing and Navigation

- File-based routing in the `app/` folder.  
- **Layouts** (`app/layout.js`) define shared structure—headers, footers, sidebars.  
- **Nested routes** allow URL segments (`/dashboard/settings`) to inherit from parent layouts.  
- Navigation via Next.js `<Link>` and `useRouter` for client-side transitions and route guards.

## 7. Performance Optimization

- **Automatic Code Splitting**: Next.js only serves code needed for each page.  
- **Dynamic Imports**: `const Widget = dynamic(() => import('...'))` for non-critical components.  
- **Image Optimization**: use `next/image` for responsive, lazy-loaded images.  
- **Asset Minification**: configured out of the box by Next.js.  
- **Tailwind Purge**: removes unused CSS in production.  
- **Prefetching**: Next.js prefetches linked pages in the viewport.

## 8. Testing and Quality Assurance

- **Linting/Formatting**: ESLint with TypeScript rules, Prettier for consistent styling.  
- **Unit Tests**: Jest + React Testing Library for component logic and rendering.  
- **Integration Tests**: Testing Library + MSW (Mock Service Worker) to mock Supabase endpoints.  
- **End-to-End Tests**: Cypress or Playwright scripts to run through critical user flows (login, view leaderboard, etc.).  
- **CI Pipeline**: GitHub Actions to run lint, type checks, tests on each pull request.

## 9. Conclusion and Overall Frontend Summary

This guideline lays out a clear, scalable, and maintainable approach for building the web interface of the Saweria-Roblox-Supabase integration. By combining Next.js’s modern App Router, a utility-first styling system (Tailwind + theme), accessible UI primitives (shadcn/ui), and well-tested, component-based code, we ensure:

- **Fast load times** and **minimal client bundles**.  
- **Consistent look and feel** with a shared design system.  
- **Accessibility** that reaches all users.  
- **Easy onboarding** for new developers through clear folder structures and coding standards.

Following these guidelines will keep the frontend aligned with the project’s goals of reliability, performance, and a delightful user experience.