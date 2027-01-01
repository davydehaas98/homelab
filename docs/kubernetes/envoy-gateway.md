# Envoy Gateway

Source: [`kubernetes/core/envoy-gateway/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/core/envoy-gateway)

The entry point of all web traffic, through the Gateway API. An app is published with an `HTTPRoute` on one of two
gateways:

| Gateway                 | Addresses                         | Names                                                  |
| ----------------------- | --------------------------------- | ------------------------------------------------------ |
| `envoy-gateway`         | `192.168.10.56`, `192.168.200.56` | `davydehaas.dev` and `davydehaas.nl`, from the internet |
| `envoy-gateway-private` | `192.168.200.61`                  | `*.mcp` and `*.lan.davydehaas.dev`, home network only  |

It also does, for every route:

- TLS with the certificates of [cert-manager](cert-manager.md), HTTP/3, and a redirect from HTTP.
- Security headers. The content security policy and frame options are only added where an app sets none.
- Its own error page on 502, 503 and 504, and a 404 page for unknown names.

The web application firewall, Coraza with the OWASP rules (`templates/waf.yaml`), runs on the private gateway only for
now. It logs attacks and blocks nothing. It does not inspect request bodies, and a value that matches, such as a cookie,
ends up in Loki. Check that its module supports the new Envoy version before updating either.

The login in front of an app is a `SecurityPolicy` of the app, see [Authentik](authentik.md).

Also here: the redirects from `davydehaas.nl` (`nlRedirects` in `values.yaml`), and the route to Plex, which points at
the address of `midgard-0`.
