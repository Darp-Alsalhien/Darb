/** Everything one language needs, built as its own chunk. */
import base from "../locales/de.json";
import app from "../locales/app-de.json";
import family from "../locales/family-de.json";
import journey from "../locales/journey-de.json";
import staff from "../locales/staff-de.json";

export default { common: base.common, auth: base.auth, app, journey, family, staff };
