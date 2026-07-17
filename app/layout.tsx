import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Sefer-Med",
  description: "Medical Article Analyzer",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
