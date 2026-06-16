import "./globals.css";
import { Providers } from "./providers";

export const metadata = {
  title: "OmzetAi - Smart POS System",
  description: "Aplikasi POS modern dengan AI Assistant, powered by Supabase and Cerebras AI",
};

export default function RootLayout({ children }) {
  return (
    <html lang="id">
      <body>
        <Providers>{children}</Providers>
      </body>
    </html>
  );
}
