// Keep production configuration intact; adjust only the isolated test project.
import fs from 'node:fs';
const [source, target] = process.argv.slice(2);
let config = fs.readFileSync(source, 'utf8');
config = config.replace('project_id = "atcha"', 'project_id = "atcha-verification"');
for (const [from, to] of [[54320, 55320], [54321, 55321], [54322, 55322], [54323, 55323], [54324, 55326], [8083, 8183]]) {
  config = config.replaceAll(`port = ${from}`, `port = ${to}`);
}
const section = (name, update) => {
  const header = `[${name}]`;
  const start = config.indexOf(header);
  if (start < 0) throw new Error(`Missing configuration section ${name}`);
  const end = config.indexOf('\n[', start + header.length);
  const stop = end < 0 ? config.length : end;
  config = config.slice(0, start) + update(config.slice(start, stop)) + config.slice(stop);
};
for (const name of ['auth.external.apple', 'auth.external.google', 'studio', 'realtime', 'local_smtp']) {
  section(name, (value) => value.replace('enabled = true', 'enabled = false'));
}
section('auth.email', (value) => value
  .replace('enable_confirmations = true', 'enable_confirmations = false')
  .replace('max_frequency = "60s"', 'max_frequency = "1s"'));
config += `
[auth.rate_limit]
email_sent = 10000
token_refresh = 10000
sign_in_sign_ups = 10000
token_verifications = 10000

[auth.email.smtp]
enabled = true
host = "host.docker.internal"
port = 55325
user = "mail"
pass = "mail"
admin_email = "no-reply@atcha.local"
sender_name = "ATCHA"
`;
fs.writeFileSync(target, config);
