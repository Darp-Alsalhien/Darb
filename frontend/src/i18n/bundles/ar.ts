/** Everything one language needs, built as its own chunk. */
import base from "../locales/ar.json";
import app from "../locales/app-ar.json";
import family from "../locales/family-ar.json";
import journey from "../locales/journey-ar.json";
import staff from "../locales/staff-ar.json";

export default { common: base.common, auth: base.auth, app, journey, family, staff };
