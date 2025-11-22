#include "bsd.h"
#include "../arch/memory.h"
#include "../kernel.h"

static proc_t* proc_list = NULL;
static pid_t next_pid = 1;
static file_t* file_table = NULL;
static int next_fd = 0;
static vnode_t* vnode_cache = NULL;

void bsd_init(void) {
    proc_list = NULL;
    next_pid = 1;
    file_table = NULL;
    next_fd = 0;
    vnode_cache = NULL;
    proc_t* init = (proc_t*)kmalloc(sizeof(proc_t));
    if (init) {
        init->pid = next_pid++;
        init->ppid = 0;
        init->mach_task = mach_task_create();
        init->uid = 0;
        init->gid = 0;
        strncpy(init->name, "init", sizeof(init->name) - 1);
        init->next = proc_list;
        proc_list = init;
        kprintf("[BSD] Processus init créé (PID: %u)\n", init->pid);
    }
}

pid_t bsd_fork(void) {
    proc_t* parent = proc_list;
    if (!parent) {
        return -1;
    }
    
    proc_t* child = (proc_t*)kmalloc(sizeof(proc_t));
    if (!child) {
        return -1;
    }
    
    child->pid = next_pid++;
    child->ppid = parent->pid;
    child->mach_task = mach_task_create();
    child->uid = parent->uid;
    child->gid = parent->gid;
    strncpy(child->name, parent->name, sizeof(child->name) - 1);
    child->next = proc_list;
    proc_list = child;
    
    kprintf("[BSD] Fork: nouveau processus %u créé (parent: %u)\n", 
            child->pid, parent->pid);
    
    return child->pid;
}

int bsd_execve(const char* path, char* const argv[], char* const envp[]) {
    kprintf("[BSD] execve: %s\n", path);
    return 0;
}

pid_t bsd_getpid(void) {
    proc_t* proc = proc_list;
    return proc ? proc->pid : 0;
}

int bsd_open(const char* path, int flags) {
    file_t* file = (file_t*)kmalloc(sizeof(file_t));
    if (!file) {
        return -1;
    }
    file->fd = next_fd++;
    file->inode = 0;
    file->offset = 0;
    file->mode = 0644;
    file->next = file_table;
    file_table = file;
    
    kprintf("[BSD] open: %s (fd: %d)\n", path, file->fd);
    return file->fd;
}

int bsd_close(int fd) {
    file_t* file = file_table;
    file_t* prev = NULL;
    
    while (file && file->fd != fd) {
        prev = file;
        file = file->next;
    }
    
    if (!file) {
        return -1;
    }
    
    if (prev) {
        prev->next = file->next;
    } else {
        file_table = file->next;
    }
    
    kfree(file);
    kprintf("[BSD] close: fd %d\n", fd);
    return 0;
}

ssize_t bsd_read(int fd, void* buf, size_t count) {
    file_t* file = file_table;
    while (file && file->fd != fd) {
        file = file->next;
    }
    if (!file) {
        return -1;
    }
    kprintf("[BSD] read: fd %d, %zu bytes\n", fd, count);
    return 0;
}

ssize_t bsd_write(int fd, const void* buf, size_t count) {
    file_t* file = file_table;
    while (file && file->fd != fd) {
        file = file->next;
    }
    if (!file) {
        return -1;
    }
    kprintf("[BSD] write: fd %d, %zu bytes\n", fd, count);
    return count;
}

int bsd_mount(const char* source, const char* target, const char* fstype) {
    kprintf("[BSD] mount: %s sur %s (type: %s)\n", source, target, fstype);
    return 0;
}

vnode_t* bsd_vnode_get(ino_t ino) {
    vnode_t* vnode = (vnode_t*)kmalloc(sizeof(vnode_t));
    if (vnode) {
        vnode->ino = ino;
        vnode->mode = 0644;
        vnode->refcount = 1;
        vnode->data = NULL;
        vnode->size = 0;
    }
    return vnode;
}

void bsd_vnode_put(vnode_t* vnode) {
    if (vnode) {
        vnode->refcount--;
        if (vnode->refcount == 0) {
            kfree(vnode->data);
            kfree(vnode);
        }
    }
}

