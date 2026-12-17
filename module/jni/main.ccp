#include <cstdlib>
#include <cstring>
#include <dlfcn.h>
#include <android/log.h>
#include "zygisk.hpp"

#define LOG_TAG "YasvaraZygisk"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

// Sesuaikan path jika kamu menaruh .so di lokasi lain (misal di dalam /data/adb/modules/...)
static constexpr const char *kYasvaraLibPath = "/system/lib64/libyasvara_integrity_jni.so";

using zygisk::Api;
using zygisk::AppSpecializeArgs;
using zygisk::ServerSpecializeArgs;

class YasvaraModule : public zygisk::ModuleBase {
public:
    void onLoad(Api *api, JNIEnv *env) override {
        this->api = api;
        this->env = env;
    }

    // Tidak perlu ikut campur ke proses aplikasi biasa
    void preAppSpecialize(AppSpecializeArgs *args) override {
        api->setOption(zygisk::Option::DLCLOSE_MODULE_LIBRARY);
    }

    void preSystemServerSpecialize(ServerSpecializeArgs *args) override {
        LOGI("preSystemServerSpecialize: menyiapkan Yasvara di system_server");
    }

    void postSystemServerSpecialize(const ServerSpecializeArgs *args) override {
        LOGI("postSystemServerSpecialize: mulai memuat %s", kYasvaraLibPath);

        // 1. Muat library native menggunakan dlopen
        void *handle = dlopen(kYasvaraLibPath, RTLD_NOW | RTLD_GLOBAL);
        if (!handle) {
            LOGE("Gagal dlopen %s: %s", kYasvaraLibPath, dlerror());
            return;
        }
        LOGI("Berhasil memuat libyasvara_integrity_jni.so (handle=%p)", handle);

        // 2. (Opsional) Panggil JNI_OnLoad jika library kamu mengekspornya
        using JNIOnLoadFunc = jint (*)(JavaVM *, void *);
        auto jniOnLoad = reinterpret_cast<JNIOnLoadFunc>(dlsym(handle, "JNI_OnLoad"));
        if (jniOnLoad && env) {
            JavaVM *vm = nullptr;
            if (env->GetJavaVM(&vm) == JNI_OK && vm != nullptr) {
                jint ver = jniOnLoad(vm, nullptr);
                LOGI("JNI_OnLoad dipanggil, return version: 0x%x", ver);
            } else {
                LOGE("Gagal mendapatkan JavaVM dari JNIEnv");
            }
        } else {
            LOGI("JNI_OnLoad tidak ditemukan atau tidak diperlukan");
        }

        // 3. (Opsional) Jika ada fungsi init khusus dari Rust/C++ yang ingin dipanggil:
        // using InitFunc = int (*)();
        // auto yasvaraInit = reinterpret_cast<InitFunc>(dlsym(handle, "yasvara_init"));
        // if (yasvaraInit) {
        //     int res = yasvaraInit();
        //     LOGI("yasvara_init() return: %d", res);
        // }
    }

private:
    Api *api = nullptr;
    JNIEnv *env = nullptr;
};

// Daftarkan module ke Zygisk
REGISTER_ZYGISK_MODULE(YasvaraModule)
