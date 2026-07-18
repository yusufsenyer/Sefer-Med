import "./globals.css";

export const metadata = {
  title: "Sefer-Med Frontend",
  description: "Sefer-Med frontend prototype built with Next.js",
};

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
