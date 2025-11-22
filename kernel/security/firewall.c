#include "firewall.h"
#include "../kernel.h"

static firewall_rule_t rules[MAX_FIREWALL_RULES];
static u_int32_t rule_count = 0;
static bool firewall_enabled_flag = false;
static bool firewall_initialized = false;

int firewall_init(void) {
    rule_count = 0;
    firewall_enabled_flag = true;
    firewall_initialized = true;
    
    firewall_rule_t default_deny = {0};
    default_deny.source_ip = 0;
    default_deny.dest_ip = 0;
    default_deny.source_port = 0;
    default_deny.dest_port = 0;
    default_deny.protocol = 0;
    default_deny.action = FIREWALL_ACTION_DENY;
    default_deny.enabled = true;
    firewall_add_rule(&default_deny);
    
    kprintf("[Firewall] Initialized\n");
    return 0;
}

int firewall_add_rule(const firewall_rule_t* rule) {
    if (!firewall_initialized || !rule) {
        return -1;
    }
    
    if (rule_count >= MAX_FIREWALL_RULES) {
        return -1;
    }
    
    memcpy(&rules[rule_count], rule, sizeof(firewall_rule_t));
    rule_count++;
    
    return 0;
}

int firewall_check_connection(u_int32_t src_ip, u_int32_t dst_ip, u_int16_t src_port, u_int16_t dst_port, u_int8_t protocol) {
    if (!firewall_initialized || !firewall_enabled_flag) {
        return 0;
    }
    
    for (u_int32_t i = 0; i < rule_count; i++) {
        if (!rules[i].enabled) {
            continue;
        }
        
        bool match = true;
        if (rules[i].source_ip != 0 && rules[i].source_ip != src_ip) {
            match = false;
        }
        if (rules[i].dest_ip != 0 && rules[i].dest_ip != dst_ip) {
            match = false;
        }
        if (rules[i].source_port != 0 && rules[i].source_port != src_port) {
            match = false;
        }
        if (rules[i].dest_port != 0 && rules[i].dest_port != dst_port) {
            match = false;
        }
        if (rules[i].protocol != 0 && rules[i].protocol != protocol) {
            match = false;
        }
        
        if (match) {
            if (rules[i].action == FIREWALL_ACTION_DENY) {
                kprintf("[Firewall] Blocked connection\n");
                return -1;
            }
            if (rules[i].action == FIREWALL_ACTION_ALLOW) {
                return 0;
            }
        }
    }
    
    return -1;
}

int firewall_enable(void) {
    firewall_enabled_flag = true;
    kprintf("[Firewall] Enabled\n");
    return 0;
}

int firewall_disable(void) {
    firewall_enabled_flag = false;
    kprintf("[Firewall] Disabled\n");
    return 0;
}

bool firewall_is_enabled(void) {
    return firewall_enabled_flag;
}

