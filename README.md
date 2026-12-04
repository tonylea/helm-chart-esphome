# ESPHome Helm Chart

![Downloads](https://img.shields.io/github/downloads/tonylea/helm-chart-esphome/total)

Deploys [ESPHome Device Builder](https://esphome.io) from its official image, [`ghcr.io/esphome/esphome`](https://github.com/esphome/esphome).

Devices are written in the chart's values, so they can live in git.

- Changing a device takes effect within a couple of minutes, without a restart.
- Adding or removing a device restarts the pod.
- A change saved in the web UI lasts until the pod restarts, then the values win.

Compilers and build files are deleted with the pod, so the first build after a restart takes longer.

## Values

| Value | Default |
| --- | --- |
| `image.tag` | the chart's `appVersion` |
| `timezone` | `Europe/London`; also used by devices that don't set their own |
| `resources` | none |
| `devices` | none; each device's YAML, by name |
| `existingSecret` | none |
| `persistence.config.existingClaim` | none; the chart creates a claim |
| `persistence.config.storageClassName` | the cluster's default class |
| `persistence.config.size` | `100Mi` |
| `persistence.cache.storageClassName` | the cluster's default class |
| `persistence.cache.size` | `8Gi` |
| `httpRoute.parentRefs` | none; the chart creates a route when set |
| `httpRoute.hostnames` | none |

## Requirements

- Block storage for both volumes.
- A fixed IP address in each device's `wifi` settings, as the pod can't find devices by their `.local` names.
- A Secret with a `secrets.yaml` key, if devices use `!secret`.
- The Gateway API's `HTTPRoute` CRD, if `httpRoute.parentRefs` is set.

## Usage

```sh
helm repo add esphome https://tonylea.github.io/helm-chart-esphome
helm install esphome esphome/esphome --values my-values.yaml
```

```yaml
existingSecret: esphome
devices:
  kitchen: |
    esphome:
      name: kitchen
    esp32:
      variant: esp32
    wifi:
      ssid: !secret wifi_ssid
      password: !secret wifi_password
      manual_ip:
        static_ip: 192.0.2.10
        gateway: 192.0.2.1
        subnet: 255.255.255.0
```

`helm test esphome` checks that ESPHome can load every device.

## Development

Pull requests run:

- `helm lint --strict`, and the rendered chart checked by kubeconform against Kubernetes 1.37.
- helm-unittest's tests in `tests/`.
- An install in a kind cluster, with a test device and the Secret in `ci/kind`.

Commits follow Conventional Commits.
Releases are versioned and tagged automatically from `main`, and published to the Helm repository on this repo's GitHub Pages.
