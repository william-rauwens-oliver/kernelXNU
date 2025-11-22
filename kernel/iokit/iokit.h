#ifndef IOKIT_H
#define IOKIT_H

#include "../kernel.h"

typedef struct IORegistryEntry IORegistryEntry;
typedef struct IOService IOService;
typedef struct IODevice IODevice;

typedef struct IORegistryEntry {
    char name[64];
    u_int32_t refcount;
    struct IORegistryEntry* parent;
    struct IORegistryEntry* children;
    struct IORegistryEntry* next;
    void* properties;
} IORegistryEntry;

typedef struct IOService {
    IORegistryEntry base;
    bool active;
    u_int32_t state;
} IOService;

typedef struct IODevice {
    IOService service;
    u_int32_t device_id;
    u_int32_t vendor_id;
    void* driver;
} IODevice;

void iokit_init(void);
IORegistryEntry* iokit_registry_root(void);
int iokit_registry_set_property(IORegistryEntry* entry, const char* key, void* value);
void* iokit_registry_get_property(IORegistryEntry* entry, const char* key);
IOService* iokit_service_create(const char* name);
int iokit_service_start(IOService* service);
int iokit_service_stop(IOService* service);
IODevice* iokit_device_create(u_int32_t vendor_id, u_int32_t device_id);
int iokit_device_attach_driver(IODevice* device, void* driver);

void iokit_keyboard_init(void);
void iokit_display_init(void);
void iokit_storage_init(void);

#endif

