import { Suspense } from "react";
import { redirect } from "next/navigation";
import { GoogleSignInButton } from "@/features/auth/google-sign-in-button";
import { createClient } from "@/lib/supabase/server";

async function LoginContent({
  searchParams,
}: {
  searchParams: PageProps<"/login">["searchParams"];
}) {
  const params = await searchParams;
  const error = typeof params.error === "string" ? params.error : undefined;
  const next = typeof params.next === "string" ? params.next : undefined;

  if (
    process.env.NEXT_PUBLIC_SUPABASE_URL &&
    process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
  ) {
    const supabase = await createClient();
    const { data } = await supabase.auth.getClaims();
    if (data?.claims?.sub) {
      redirect(
        next && next.startsWith("/") && !next.startsWith("//")
          ? next
          : "/my-list",
      );
    }
  }

  return (
    <>
      {error ? (
        <p
          role="alert"
          className="rounded-lg border border-red-200 bg-red-50 px-3 py-2 text-sm text-red-700 dark:border-red-900/50 dark:bg-red-950/40 dark:text-red-300"
        >
          {error === "auth_callback_failed"
            ? "Could not complete sign-in. Please try again."
            : error}
        </p>
      ) : null}

      <GoogleSignInButton next={next} />
    </>
  );
}

export default function LoginPage({ searchParams }: PageProps<"/login">) {
  return (
    <section className="space-y-6">
      <div className="space-y-2">
        <h1 className="text-2xl font-semibold tracking-tight">Sign in</h1>
        <p className="text-sm text-zinc-600 dark:text-zinc-400">
          Sign in with Google to view your family wishlists.
        </p>
      </div>

      <Suspense fallback={<GoogleSignInButton />}>
        <LoginContent searchParams={searchParams} />
      </Suspense>
    </section>
  );
}
