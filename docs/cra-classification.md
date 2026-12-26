# CRA product classification

Self assessment, not legal advice. Date: 24 December 2026.

## Product

An industrial computer that reads measurements from machines, processes them
locally and sends them over a protected connection to a server run by the
customer. It does not control the machines.

| Assumption | Value |
| :--- | :--- |
| Location | Locked cabinet on the factory floor |
| Network | Outgoing connection to the server only, no access from outside |
| Maintenance | By a technician on site, and remotely |
| Not part of the product | The machines, the factory network, the server |

This is a reference product. It is not placed on the market.

## Result

**Default category.** Conformity can be assessed by internal control
(Module A).

Under Article 7(1) the core functionality of the whole product decides the
category. Integrating an important product does not by itself change it.

| Annex III category | Why it does not apply |
| :--- | :--- |
| Operating systems (Class I) | A component, not the core function |
| Boot managers (Class I) | A component, not the core function |
| Routers and switches (Class I) | Does not forward traffic between networks |
| Network management systems (Class I) | Does not monitor or configure network equipment |
| Firewalls, hypervisors (Class II) | The packet filter protects only the device itself |

## When to repeat this assessment

- The Yocto image is supplied on its own. It is then an operating system,
  Class I.
- The device forwards traffic, offers VPN access or manages other devices.
- The device controls a machine or has a safety function.
- The manufacturer runs the server. Remote data processing can then be part of
  the product.

## Sources

- Regulation (EU) 2024/2847, Article 7, Article 32, Annex III
- Implementing Regulation (EU) 2025/2392, Annex I
- Commission guidance C/2026/6013