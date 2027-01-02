# Certificates of your own house

Hermes checks the certificate of every server it talks to, against the trust store of the system. That check cannot be switched off. Behind a company proxy, or with a server that has a private authority (CA), tell Hermes which authority to trust besides.

**For everything Hermes does** (models, MCP servers, channels, sign-ins), name a PEM file in the environment or in `~/.hermes/.env`:

```
SSL_CERT_FILE=/etc/ssl/company-ca.pem
```

Its certificates are added to those of the system. Start Hermes again after a change, a running gateway too.

**For one endpoint**, in `config.yaml`:

```yaml
providers:
  lab:
    base_url: https://llm.lab.example:8443/v1
    ssl_ca_cert: ~/lab-ca.pem
mcp_servers:
  maps:
    url: https://maps.lab.example/mcp
    ssl_verify: ~/lab-ca.pem
```

For that host these certificates count in place of the system's, and nowhere else. They count for every port of the host. A server certificate that signed itself can be named as well, if it is not marked as an authority.

**A certificate for a server of your own** that signs itself. Plain `openssl req -x509` marks it as an authority, and Hermes refuses such a one. This makes one that works:

```sh
openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj /CN=own \
  -addext subjectAltName=DNS:llm.lab.example -addext basicConstraints=CA:FALSE \
  -keyout key.pem -out cert.pem
```

Put the name of your server after `DNS:`, or write `IP:` and its address. The server gets both files, Hermes only `cert.pem` as `ssl_ca_cert`.

**For one sign-in**: `hermes auth add <provider> --ca-bundle company-ca.pem`. Later requests need `SSL_CERT_FILE`.

`hermes doctor` shows which files are in use and how many certificates each one holds. A file that is missing or damaged adds nothing, and Hermes says so when it starts.

Not possible: `ssl_verify: false`, `--insecure`, and a certificate of your own that the server asks for (`client_cert`). Servers and proxies must speak TLS 1.3.
