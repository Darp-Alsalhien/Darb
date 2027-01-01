import { readFileSync } from "node:fs";

/**
 * Super admins cannot be created through the API (self-registration rejects SUPER_ADMIN), so the
 * test stack seeds one. Credentials come from SUPER_ADMIN_EMAIL / SUPER_ADMIN_PASSWORD when set,
 * otherwise from the stack's git-ignored accounts.json. Nothing here is printed.
 */
const ACCOUNTS_FILE = new URL(
  "../../orchestration/living-path/stack/accounts.json",
  import.meta.url,
);

export function superAdminCredentials(): { email: string; password: string } {
  const email = process.env.SUPER_ADMIN_EMAIL;
  const password = process.env.SUPER_ADMIN_PASSWORD;
  if (email && password) return { email, password };

  const accounts = JSON.parse(
    readFileSync(ACCOUNTS_FILE, "utf8").replace(/^\uFEFF/, ""),
  ) as { email: string; password: string; role: string }[];
  const admin = accounts.find((account) => account.role === "super_admin");
  if (!admin) {
    throw new Error("No super admin in accounts.json; set SUPER_ADMIN_EMAIL and SUPER_ADMIN_PASSWORD.");
  }
  return { email: admin.email, password: admin.password };
}
