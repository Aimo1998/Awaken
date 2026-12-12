//
//  AwakenShim.h
//  Awaken
//
//  Swift 无法直接调用可变参数 syscall()，这里做一层 C 包装。
//

#ifndef AwakenShim_h
#define AwakenShim_h

#include <stddef.h>
#include <stdint.h>
#include <stdbool.h>
#include <sys/types.h>

/// 直接走 SYS_lstat 原始系统调用（绕过 libc 层可能的 Hook）
int awaken_raw_lstat(const char *path, void *statBuf);

/// 直接走 SYS_stat
int awaken_raw_stat(const char *path, void *statBuf);

/// csops：查询进程代码签名状态
int awaken_csops(uint32_t pid, uint32_t ops, void *useraddr, uint32_t usersize);

/// CS_OPS_STATUS
#define AWAKEN_CS_OPS_STATUS 0

/// csflags 常量
#define AWAKEN_CS_VALID       0x00000001
#define AWAKEN_CS_DEBUGGED    0x10000000
#define AWAKEN_CS_RESTRICT    0x00000800
#define AWAKEN_CS_HARD        0x00000100
#define AWAKEN_CS_KILL        0x00000200
#define AWAKEN_CS_PLATFORM    0x00000400

/// 读取 kern.bootargs，成功返回 true
bool awaken_read_bootargs(char *buf, size_t bufSize, size_t *outLen);

/// 判断地址是否落在任一已加载映像范围内（用于指针完整性启发式检测）
bool awaken_address_in_image(uintptr_t addr);

/// 统计当前进程 RWX 内存页数量
int awaken_count_rwx_regions(void);

/// 探测本机 TCP 端口是否开放（用于 Frida 27042 检测）
bool awaken_port_open(int port, int timeoutMs);


#pragma mark - 供 Swift 调用的底层封装（Swift 侧这些符号不可用）

/// 已加载映像数量
int awaken_dyld_image_count(void);

/// 第 index 个已加载映像的路径（无则返回 NULL）
const char *awaken_dyld_image_name(int index);

/// 调用 ptrace(PT_DENY_ATTACH,...)，返回原始结果（0 或被 hook）
int awaken_ptrace_deny_attach(void);

/// 通过 SYS_fork 直接创建子进程（Swift 的 fork() 被标 unavailable）
int awaken_fork_raw(void);

/// 取挂载点，写入 out（'\n' 分隔），返回写入字节数
int awaken_mount_points(char *out, size_t outSize);

/// 取全部进程名，写入 out（'\n' 分隔），返回字节数
int awaken_list_process_names(char *out, size_t outSize);


// ===== 挂载点与映像分析 =====
bool awaken_root_writable(void);
bool awaken_mount_flags(const char *path, uint32_t *outFlags);
void *awaken_dyld_image_header(int index);
int  awaken_mount_count(void);


// ===== 自身 Mach-O =====
int  awaken_self_load_dylibs(char *out, size_t outSize);
bool awaken_self_header_info(uint32_t *outNcmds, uint32_t *outSizeofcmds);

bool awaken_self_cryptid(uint32_t *outCryptid);
int  awaken_image_load_dylibs(int index, char *out, size_t outSize);

// ===== 主程序 __TEXT / LC_MAIN =====
bool awaken_self_text_range(uint64_t *outFileOff, uint64_t *outFileSize,
                            uint32_t *outInitProt, uint32_t *outMaxProt);
bool awaken_self_entry_offset(uint64_t *outEntryOff);

/// 读取指定 pid 的进程名（p_comm），成功返回 true
bool awaken_process_name(int pid, char *out, size_t outSize);

#endif /* AwakenShim_h */

