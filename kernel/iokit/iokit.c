#include "iokit.h"
#include "../arch/memory.h"
#include "../kernel.h"
#include "../stdarg.h"

static IORegistryEntry* registry_root = NULL;

void iokit_init(void) {
    registry_root = (IORegistryEntry*)kmalloc(sizeof(IORegistryEntry));
    if (registry_root) {
        strncpy(registry_root->name, "IODeviceTree", sizeof(registry_root->name) - 1);
        registry_root->refcount = 1;
        registry_root->parent = NULL;
        registry_root->children = NULL;
        registry_root->next = NULL;
        registry_root->properties = NULL;
    }
    iokit_keyboard_init();
    iokit_display_init();
    iokit_storage_init();
}

IORegistryEntry* iokit_registry_root(void) {
    return registry_root;
}

int iokit_registry_set_property(IORegistryEntry* entry, const char* key, void* value) {
    if (!entry || !key) {
        return -1;
    }
    kprintf("[IOKit] Propriété '%s' définie pour '%s'\n", key, entry->name);
    return 0;
}

void* iokit_registry_get_property(IORegistryEntry* entry, const char* key) {
    if (!entry || !key) {
        return NULL;
    }
    return NULL;
}
IOService* iokit_service_create(const char* name) {
    IOService* service = (IOService*)kmalloc(sizeof(IOService));
    if (!service) {
        return NULL;
    }
    
    strncpy(service->base.name, name, sizeof(service->base.name) - 1);
    service->base.refcount = 1;
    service->base.parent = registry_root;
    service->base.children = NULL;
    service->base.next = registry_root->children;
    registry_root->children = (IORegistryEntry*)service;
    service->base.properties = NULL;
    service->active = false;
    service->state = 0;
    
    kprintf("[IOKit] Service '%s' créé\n", name);
    return service;
}

int iokit_service_start(IOService* service) {
    if (!service) {
        return -1;
    }
    service->active = true;
    kprintf("[IOKit] Service '%s' démarré\n", service->base.name);
    return 0;
}

int iokit_service_stop(IOService* service) {
    if (!service) {
        return -1;
    }
    service->active = false;
    kprintf("[IOKit] Service '%s' arrêté\n", service->base.name);
    return 0;
}

IODevice* iokit_device_create(u_int32_t vendor_id, u_int32_t device_id) {
    IODevice* device = (IODevice*)kmalloc(sizeof(IODevice));
    if (!device) {
        return NULL;
    }
    
    device->service.base.refcount = 1;
    device->service.active = false;
    device->service.state = 0;
    device->device_id = device_id;
    device->vendor_id = vendor_id;
    device->driver = NULL;
    
    snprintf(device->service.base.name, sizeof(device->service.base.name),
             "device_%04x:%04x", vendor_id, device_id);
    
    kprintf("[IOKit] Périphérique créé: %s\n", device->service.base.name);
    return device;
}

int iokit_device_attach_driver(IODevice* device, void* driver) {
    if (!device) {
        return -1;
    }
    device->driver = driver;
    kprintf("[IOKit] Driver attaché au périphérique '%s'\n", device->service.base.name);
    return 0;
}

void iokit_keyboard_init(void) {
    IOService* keyboard = iokit_service_create("IOKeyboard");
    if (keyboard) {
        iokit_service_start(keyboard);
    }
}

void iokit_display_init(void) {
    IOService* display = iokit_service_create("IODisplay");
    if (display) {
        iokit_service_start(display);
    }
}

void iokit_storage_init(void) {
    IOService* storage = iokit_service_create("IOStorage");
    if (storage) {
        iokit_service_start(storage);
    }
}

