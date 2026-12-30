#define _GNU_SOURCE
#include <dlfcn.h>
#include <xf86drmMode.h>

drmModeConnectorPtr drmModeGetConnector(int fd, uint32_t id) {
    static drmModeConnectorPtr (*real)(int, uint32_t);
    if (!real) real = dlsym(RTLD_NEXT, "drmModeGetConnector");
    drmModeConnectorPtr c = real(fd, id);
    if (!c || c->connector_type != DRM_MODE_CONNECTOR_HDMIA) return c;
    int idx = -1;
    for (int i = 0; i < c->count_modes; i++)
        if (c->modes[i].hdisplay == 1280 && c->modes[i].vdisplay == 720 && c->modes[i].vrefresh == 60)
            idx = i;
    if (idx >= 0) {
        for (int i = 0; i < c->count_modes; i++) c->modes[i].type &= ~DRM_MODE_TYPE_PREFERRED;
        c->modes[idx].type |= DRM_MODE_TYPE_PREFERRED;
    }
    return c;
}

