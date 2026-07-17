import Link from "next/link";

export default function Home() {
  return (
    <main className="p-8 font-mono">
      <h1 className="text-xl font-bold mb-4">Sefer-Med</h1>
      <p className="mb-4">Medical Article Analysis Platform</p>
      <Link href="/test-analyzer" className="text-blue-600 underline">
        Test Analyzer →
      </Link>
    </main>
  );
}
