"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  BarChart3,
  Bot,
  Boxes,
  HelpCircle,
  History,
  LayoutDashboard,
  LogOut,
  ReceiptText,
  Settings,
  Store,
} from "lucide-react";
import { useUser } from "@/app/providers";

const navItems = [
  { href: "/kasir", label: "Kasir", icon: ReceiptText },
  { href: "/", label: "Dashboard", icon: LayoutDashboard },
  { href: "/produk", label: "Produk", icon: Boxes },
  { href: "/riwayat", label: "Riwayat", icon: History },
  { href: "/laporan", label: "Laporan", icon: BarChart3 },
  { href: "/ai-assistant", label: "AI Assistant", icon: Bot },
];

const footerItems = [
  { href: "/pengaturan", label: "Pengaturan", icon: Settings },
];

const titles = {
  "/": "Dashboard",
  "/kasir": "Register",
  "/produk": "Produk",
  "/riwayat": "Riwayat Pesanan",
  "/laporan": "Laporan",
  "/ai-assistant": "AI Assistant",
  "/pengaturan": "Pengaturan",
};

export function AppShell({ children, rightPanel, search }) {
  const pathname = usePathname();
  const router = useRouter();
  const { user, signOut } = useUser();

  const handleSignOut = async () => {
    await signOut();
    router.push("/login");
  };

  return (
    <main className="app-shell">
      <aside className="sidebar" aria-label="Navigasi utama">
        <Link className="brand" href="/">
          <span className="brand-mark">O</span>
          <span>OmzetAi</span>
        </Link>
        <nav className="nav-list">
          {navItems.map((item) => {
            const Icon = item.icon;
            const active = pathname === item.href;
            return (
              <Link className={`nav-item ${active ? "active" : ""}`} href={item.href} key={item.href}>
                <Icon size={20} />
                <span>{item.label}</span>
              </Link>
            );
          })}
        </nav>
        <div className="nav-footer">
          {footerItems.map((item) => {
            const Icon = item.icon;
            const active = pathname === item.href;
            return (
              <Link className={`nav-item ${active ? "active" : ""}`} href={item.href} key={item.href}>
                <Icon size={20} />
                <span>{item.label}</span>
              </Link>
            );
          })}
          <button className="nav-item" onClick={handleSignOut} type="button">
            <LogOut size={20} />
            <span>Logout</span>
          </button>
        </div>
      </aside>

      <section className="workspace">
        <header className="topbar">
          <div>
            <p className="eyebrow">OmzetAi - Smart POS System</p>
            <h1>{titles[pathname] ?? "OmzetAi"}</h1>
          </div>
          {search}
          <div className="profile">
            <button className="icon-button" type="button" aria-label="Notifikasi">
              <Store size={18} />
            </button>
            <button className="icon-button" type="button" aria-label="Bantuan">
              <HelpCircle size={18} />
            </button>
            <div className="avatar">SM</div>
            <div>
              <strong>{user?.email ?? "Store Manager"}</strong>
              <span>Main Branch</span>
            </div>
          </div>
        </header>
        {rightPanel ? (
          <div className="content-grid">
            <section className="main-panel">{children}</section>
            {rightPanel}
          </div>
        ) : (
          <section className="main-panel">{children}</section>
        )}
      </section>
    </main>
  );
}
