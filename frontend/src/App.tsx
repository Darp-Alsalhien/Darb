import { DirectionProvider } from "@base-ui/react/direction-provider";
import { QueryClientProvider } from "@tanstack/react-query";
import { useTranslation } from "react-i18next";
import { RouterProvider } from "react-router-dom";
import { Toaster } from "sonner";

import { AuthProvider } from "./features/auth/context/auth-provider.tsx";
import { useAuth } from "./features/auth/hooks/use-auth.ts";
import { WorkspaceProvider } from "./features/workspace/index.ts";
import { queryClient } from "./lib/query-client.ts";
import { router } from "./routes/index.tsx";
import { isRtlLocale } from "./i18n/index.ts";

/**
 * Keyed by the account generation: when the signed-in account changes, the pages of the previous
 * account are rebuilt, so no page keeps showing the previous account's data.
 */
function AccountRouter() {
  const { accountGeneration } = useAuth();
  return <RouterProvider key={accountGeneration} router={router} />;
}

export default function App() {
  const { i18n } = useTranslation();
  const direction = isRtlLocale(i18n.language) ? "rtl" : "ltr";

  return (
    <DirectionProvider direction={direction}>
      <QueryClientProvider client={queryClient}>
        <AuthProvider>
          <WorkspaceProvider>
            <AccountRouter />
            <Toaster
              position="top-center"
              dir={direction}
              richColors
              closeButton
              toastOptions={{
                classNames: {
                  toast: "font-sans",
                },
              }}
            />
          </WorkspaceProvider>
        </AuthProvider>
      </QueryClientProvider>
    </DirectionProvider>
  );
}
