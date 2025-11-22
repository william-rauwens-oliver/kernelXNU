#include "sandbox.h"
#include "../bsd/bsd.h"
#include "../kernel.h"

static bool sandbox_initialized = false;
static sandbox_profile_t profiles[8];
static u_int32_t profile_count = 0;
static sandboxed_process_t sandboxed_processes[MAX_SANDBOXED_PROCESSES];
static u_int32_t sandboxed_count = 0;

int sandbox_init(void) {
    sandbox_initialized = true;
    profile_count = 0;
    sandboxed_count = 0;
    
    kprintf("[Sandbox] Initialized\n");
    return 0;
}

int sandbox_create_profile(const char* name, sandbox_profile_t* profile) {
    if (!sandbox_initialized) {
        return -1;
    }
    
    if (profile_count >= 8) {
        return -1;
    }
    
    strncpy(profiles[profile_count].name, name, 63);
    profiles[profile_count].name[63] = '\0';
    profiles[profile_count].allow_filesystem_read = false;
    profiles[profile_count].allow_filesystem_write = false;
    profiles[profile_count].allow_network = false;
    profiles[profile_count].allow_process_creation = false;
    profiles[profile_count].allowed_path_count = 0;
    
    if (profile) {
        memcpy(profile, &profiles[profile_count], sizeof(sandbox_profile_t));
    }
    
    profile_count++;
    return 0;
}

int sandbox_apply_to_process(pid_t pid, sandbox_profile_t* profile) {
    if (!sandbox_initialized || !profile) {
        return -1;
    }
    
    if (sandboxed_count >= MAX_SANDBOXED_PROCESSES) {
        return -1;
    }
    
    sandboxed_processes[sandboxed_count].pid = pid;
    sandboxed_processes[sandboxed_count].profile = profile;
    sandboxed_count++;
    
    kprintf("[Sandbox] Applied profile '%s' to process %u\n", profile->name, pid);
    return 0;
}

bool sandbox_is_process_sandboxed(pid_t pid) {
    for (u_int32_t i = 0; i < sandboxed_count; i++) {
        if ((u_int32_t)sandboxed_processes[i].pid == (u_int32_t)pid) {
            return true;
        }
    }
    return false;
}

static sandbox_profile_t* sandbox_get_profile(pid_t pid) {
    for (u_int32_t i = 0; i < sandboxed_count; i++) {
        if ((u_int32_t)sandboxed_processes[i].pid == (u_int32_t)pid) {
            return sandboxed_processes[i].profile;
        }
    }
    return NULL;
}

int sandbox_check_access(pid_t pid, const char* path, bool write) {
    sandbox_profile_t* profile = sandbox_get_profile(pid);
    if (!profile) {
        return 0;
    }
    
    if (write && !profile->allow_filesystem_write) {
        kprintf("[Sandbox] Denied write access for PID %u: %s\n", pid, path);
        return -1;
    }
    
    if (!write && !profile->allow_filesystem_read) {
        bool allowed = false;
        for (u_int32_t i = 0; i < profile->allowed_path_count; i++) {
            size_t len = strlen(profile->allowed_paths[i]);
            if (strncmp(path, profile->allowed_paths[i], len) == 0) {
                allowed = true;
                break;
            }
        }
        if (!allowed) {
            kprintf("[Sandbox] Denied read access for PID %u: %s\n", pid, path);
            return -1;
        }
    }
    
    return 0;
}

int sandbox_check_network(pid_t pid) {
    sandbox_profile_t* profile = sandbox_get_profile(pid);
    if (!profile) {
        return 0;
    }
    
    if (!profile->allow_network) {
        kprintf("[Sandbox] Denied network access for PID %u\n", pid);
        return -1;
    }
    
    return 0;
}

int sandbox_check_process_creation(pid_t pid) {
    sandbox_profile_t* profile = sandbox_get_profile(pid);
    if (!profile) {
        return 0;
    }
    
    if (!profile->allow_process_creation) {
        kprintf("[Sandbox] Denied process creation for PID %u\n", pid);
        return -1;
    }
    
    return 0;
}

