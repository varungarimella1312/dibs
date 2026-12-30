"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { signOut } from "@/features/auth/actions";

const NAV_LINKS = [
  { href: "/", label: "Home" },
  { href: "/my-list", label: "My List" },
  { href: "/family", label: "Family" },
] as const;

type BottomNavProps = {
  isSignedIn: boolean;
};

export function BottomNav({ isSignedIn }: BottomNavProps) {
  const pathname = usePathname();

  return (
    <nav
      aria-label="Main navigation"
      className="fixed inset-x-0 bottom-0 z-10 border-t border-zinc-200 bg-background/95 backdrop-blur pb-[env(safe-area-inset-bottom)] dark:border-zinc-800"
    >
      <ul className="mx-auto grid max-w-md grid-cols-4">
        {NAV_LINKS.map(({ href, label }) => {
          const isActive =
            href === "/" ? pathname === "/" : pathname.startsWith(href);

          return (
            <li key={href}>
              <Link
                href={href}
                aria-current={isActive ? "page" : undefined}
                className={`flex h-14 items-center justify-center text-sm transition-colors ${
                  isActive
                    ? "font-semibold text-foreground"
                    : "text-zinc-500 hover:text-foreground dark:text-zinc-400"
                }`}
              >
                {label}
              </Link>
            </li>
          );
        })}
        <li>
          {isSignedIn ? (
            <form action={signOut}>
              <button
                type="submit"
                className="flex h-14 w-full items-center justify-center text-sm text-zinc-500 transition-colors hover:text-foreground dark:text-zinc-400"
              >
                Sign out
              </button>
            </form>
          ) : (
            <Link
              href="/login"
              aria-current={pathname.startsWith("/login") ? "page" : undefined}
              className={`flex h-14 items-center justify-center text-sm transition-colors ${
                pathname.startsWith("/login")
                  ? "font-semibold text-foreground"
                  : "text-zinc-500 hover:text-foreground dark:text-zinc-400"
              }`}
            >
              Login
            </Link>
          )}
        </li>
      </ul>
    </nav>
  );
}
