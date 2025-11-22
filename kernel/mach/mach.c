#include "mach.h"
#include "../arch/memory.h"
#include "../kernel.h"

static task_t next_task_id = 1;
static thread_t next_thread_id = 1;
static task_struct_t* task_list = NULL;
static mach_port_t next_port_id = 1;

void mach_init(void) {
    task_list = NULL;
    next_task_id = 1;
    next_thread_id = 1;
    next_port_id = 1;
    task_t kernel_task = mach_task_create();
    kprintf("[Mach] Tâche kernel créée (ID: %u)\n", kernel_task);
}
task_t mach_task_create(void) {
    task_struct_t* task = (task_struct_t*)kmalloc(sizeof(task_struct_t));
    if (!task) {
        kernel_panic("Mach: Impossible d'allouer une tâche");
    }
    
    task->id = next_task_id++;
    task->address_space = 0;
    task->threads = NULL;
    task->thread_count = 0;
    task->next = task_list;
    task_list = task;
    
    return task->id;
}

thread_struct_t* mach_thread_create(task_t task_id, void (*entry)(void*), void* arg) {
    thread_struct_t* thread = (thread_struct_t*)kmalloc(sizeof(thread_struct_t));
    if (!thread) {
        return NULL;
    }
    thread->id = next_thread_id++;
    thread->task = task_id;
    thread->stack = kmalloc(8192);
    if (!thread->stack) {
        kfree(thread);
        return NULL;
    }
    thread->stack_top = (char*)thread->stack + 8192;
    thread->state = THREAD_STATE_NEW;
    thread->priority = THREAD_PRIORITY_NORMAL;
    thread->entry_point = entry;
    thread->argument = arg;
    task_struct_t* task = task_list;
    while (task && task->id != task_id) {
        task = task->next;
    }
    
    if (task) {
        thread->next = task->threads;
        task->threads = thread;
        task->thread_count++;
    }
    
    return thread;
}

void mach_thread_start(thread_struct_t* thread) {
    if (thread->state == THREAD_STATE_NEW) {
        thread->state = THREAD_STATE_READY;
        kprintf("[Mach] Thread %u démarré\n", thread->id);
    }
}

void mach_thread_yield(void) {
    kprintf("[Mach] Thread yield\n");
}

void mach_thread_exit(void) {
    kprintf("[Mach] Thread terminé\n");
}

mach_port_t mach_port_allocate(task_t task) {
    return next_port_id++;
}

int mach_msg_send(mach_port_t port, mach_msg_t* msg) {
    kprintf("[Mach] Message envoyé au port %u\n", port);
    return 0;
}

int mach_msg_receive(mach_port_t port, mach_msg_t* msg) {
    kprintf("[Mach] Message reçu du port %u\n", port);
    return 0;
}

vm_address_t mach_vm_allocate(task_t task, vm_size_t size) {
    return (vm_address_t)kmalloc(size);
}
int mach_vm_deallocate(task_t task, vm_address_t address, vm_size_t size) {
    kfree((void*)address);
    return 0;
}

