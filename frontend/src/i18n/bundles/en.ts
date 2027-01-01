/** Everything one language needs, built as its own chunk. */
import base from "../locales/en.json";
import app from "../locales/app-en.json";
import family from "../locales/family-en.json";
import journey from "../locales/journey-en.json";
import staff from "../locales/staff-en.json";

export default { common: base.common, auth: base.auth, app, journey, family, staff };
