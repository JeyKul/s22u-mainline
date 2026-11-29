// Dump extensions, core features, limits and properties of the Xclipse 920's Vulkan driver as
// name = value lines: Samsung's (bionic build, Android HAL) or Mesa RADV (-DLOADER), for a diff.
// Run: ./run.sh /data/vkfeat > samsung.txt; vkfeat-mesa > radv.txt (on the phone's Linux)
#include <stddef.h>
#include <stdint.h>
#define VK_NO_PROTOTYPES
#include <vulkan/vulkan.h>

int printf(const char *, ...);
void *dlopen(const char *, int);
void *dlsym(void *, const char *);
char *dlerror(void);
#include "vkfeat_gen.h"

struct hw_module_t;
struct hw_device_t {
	uint32_t tag, version;
	struct hw_module_t *module;
	uint64_t reserved[12];
	int (*close)(struct hw_device_t *);
};
struct hw_module_methods_t {
	int (*open)(const struct hw_module_t *, const char *, struct hw_device_t **);
};
struct hw_module_t {
	uint32_t tag;
	uint16_t module_api_version, hal_api_version;
	const char *id, *name, *author;
	struct hw_module_methods_t *methods;
	void *dso;
	uint64_t reserved[32 - 7];
};
struct hwvulkan_device_t {
	struct hw_device_t common;
	PFN_vkEnumerateInstanceExtensionProperties EnumerateInstanceExtensionProperties;
	PFN_vkCreateInstance CreateInstance;
	PFN_vkGetInstanceProcAddr GetInstanceProcAddr;
};

static PFN_vkGetInstanceProcAddr gipa;
static VkInstance inst;
#define IF(n) PFN_vk##n n = (PFN_vk##n)gipa(inst, "vk" #n)

int main(int argc, char **argv)
{
#ifdef LOADER
	void *h = dlopen("libvulkan.so.1", 2);
	if (!h) { printf("dlopen: %s\n", dlerror()); return 1; }
	gipa = dlsym(h, "vkGetInstanceProcAddr");
	PFN_vkCreateInstance CreateInstance = (PFN_vkCreateInstance)gipa(NULL, "vkCreateInstance");
#else
	const char *lib = argc > 1 ? argv[1] : "/vendor/lib64/hw/vulkan.samsung.so";
	void *h = dlopen(lib, 2);
	if (!h) { printf("dlopen: %s\n", dlerror()); return 1; }
	struct hw_module_t *m = dlsym(h, "HMI");
	struct hwvulkan_device_t *vd;
	if (!m || m->methods->open(m, "vk0", (struct hw_device_t **)&vd)) { printf("HAL open failed\n"); return 1; }
	gipa = vd->GetInstanceProcAddr;
	PFN_vkCreateInstance CreateInstance = vd->CreateInstance;
#endif
	VkApplicationInfo ai = { VK_STRUCTURE_TYPE_APPLICATION_INFO, .apiVersion = VK_API_VERSION_1_3 };
	VkInstanceCreateInfo ici = { VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO, .pApplicationInfo = &ai };
	if (CreateInstance(&ici, NULL, &inst)) { printf("vkCreateInstance failed\n"); return 1; }
	IF(EnumeratePhysicalDevices); IF(GetPhysicalDeviceProperties); IF(GetPhysicalDeviceFeatures);
	IF(EnumerateDeviceExtensionProperties); IF(GetPhysicalDeviceFeatures2); IF(GetPhysicalDeviceProperties2);
	IF(GetPhysicalDeviceQueueFamilyProperties);
	uint32_t n = 1;
	VkPhysicalDevice pd;
	EnumeratePhysicalDevices(inst, &n, &pd);
	if (!n) { printf("no device\n"); return 1; }
	VkPhysicalDeviceProperties p;
	GetPhysicalDeviceProperties(pd, &p);
	printf("device = %s\napi = %u.%u.%u\ndriver = 0x%x\n", p.deviceName, VK_API_VERSION_MAJOR(p.apiVersion),
	       VK_API_VERSION_MINOR(p.apiVersion), VK_API_VERSION_PATCH(p.apiVersion), p.driverVersion);
	static VkExtensionProperties ext[512];
	uint32_t ne = 512;
	EnumerateDeviceExtensionProperties(pd, NULL, &ne, ext);
	for (uint32_t i = 0; i < ne; i++)
		printf("ext.%s = %u\n", ext[i].extensionName, ext[i].specVersion);
	VkPhysicalDeviceFeatures f;
	GetPhysicalDeviceFeatures(pd, &f);
	print_f10(&f);
	print_lim(&p.limits);
	static VkQueueFamilyProperties q[16];
	uint32_t nq = 16;
	GetPhysicalDeviceQueueFamilyProperties(pd, &nq, q);
	for (uint32_t i = 0; i < nq; i++)
		printf("queue%u = flags 0x%x count %u tsbits %u\n", i, q[i].queueFlags, q[i].queueCount, q[i].timestampValidBits);
	unsigned minor = VK_API_VERSION_MINOR(p.apiVersion);
	if (!GetPhysicalDeviceFeatures2 || minor < 2)
		return 0;
	VkPhysicalDeviceVulkan13Features f13 = { VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_3_FEATURES };
	VkPhysicalDeviceVulkan12Features f12 = { VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES, minor >= 3 ? &f13 : NULL };
	VkPhysicalDeviceVulkan11Features f11 = { VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_FEATURES, &f12 };
	VkPhysicalDeviceFeatures2 f2 = { VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2, &f11 };
	GetPhysicalDeviceFeatures2(pd, &f2);
	print_f11(&f11); print_f12(&f12);
	if (minor >= 3) print_f13(&f13);
	VkPhysicalDeviceVulkan13Properties p13 = { VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_3_PROPERTIES };
	VkPhysicalDeviceVulkan12Properties p12 = { VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_PROPERTIES, minor >= 3 ? &p13 : NULL };
	VkPhysicalDeviceVulkan11Properties p11 = { VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_PROPERTIES, &p12 };
	VkPhysicalDeviceProperties2 p2 = { VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2, &p11 };
	GetPhysicalDeviceProperties2(pd, &p2);
	print_p11(&p11); print_p12(&p12);
	if (minor >= 3) print_p13(&p13);
	return 0;
}
