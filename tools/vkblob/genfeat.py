#!/usr/bin/env python3
# Generate vkfeat_gen.h: printers for the core feature/limit structs, from vulkan_core.h.
import re, sys
src = open(sys.argv[1]).read()
def members(name):
    body = re.search(r'typedef struct %s \{(.*?)\} %s;' % (name, name), src, re.S).group(1)
    out = []
    for line in body.split(';'):
        line = ' '.join(line.split())
        if not line or 'sType' in line or 'pNext' in line: continue
        m = re.match(r'(?:const )?(\w+)\s+(\w+)(?:\[(\w+)\])?$', line)
        if m: out.append(m.groups())
    return out
fmt = {'VkBool32': '%u', 'uint32_t': '%u', 'int32_t': '%d', 'float': '%g', 'VkDeviceSize': '%llu', 'size_t': '%zu',
       'VkSampleCountFlags': '0x%x', 'VkShaderStageFlags': '0x%x', 'VkSubgroupFeatureFlags': '0x%x',
       'VkShaderFloatControlsIndependence': '%u', 'VkResolveModeFlags': '0x%x', 'VkPointClippingBehavior': '%u',
       'uint8_t': '%u', 'VkDriverId': '%u'}
o = []
for st, pre in [('VkPhysicalDeviceFeatures', 'f10'), ('VkPhysicalDeviceVulkan11Features', 'f11'),
                ('VkPhysicalDeviceVulkan12Features', 'f12'), ('VkPhysicalDeviceVulkan13Features', 'f13'),
                ('VkPhysicalDeviceLimits', 'lim'), ('VkPhysicalDeviceVulkan11Properties', 'p11'),
                ('VkPhysicalDeviceVulkan12Properties', 'p12'), ('VkPhysicalDeviceVulkan13Properties', 'p13')]:
    o.append('static void print_%s(const %s *s) {' % (pre, st))
    for t, n, arr in members(st):
        if t not in fmt: continue
        cast = '(unsigned long long)' if t == 'VkDeviceSize' else ('(double)' if t == 'float' else '')
        if arr and not arr.isdigit(): continue
        for k in range(int(arr) if arr else 1):
            idx = '[%d]' % k if arr else ''
            o.append('\tprintf("%s.%s%s = %s\\n", %ss->%s%s);' % (pre, n, idx, fmt[t], cast, n, idx))
    o.append('}')
open('vkfeat_gen.h', 'w').write('\n'.join(o) + '\n')
