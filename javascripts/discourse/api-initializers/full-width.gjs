import { apiInitializer } from "discourse/lib/api";

// Keep the full logo in the header while the sidebar is open; the header
// grid reserves the sidebar's width for it.
export default apiInitializer((api) => {
  api.registerValueTransformer("home-logo-minimized", ({ value, context }) =>
    value && context.showSidebar ? false : value
  );
});
