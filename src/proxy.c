#include <windows.h>

static void load_optiscaler_next_to_proxy(HINSTANCE self) {
    static const wchar_t optiscaler_name[] = L"OptiScaler.dll";

    wchar_t path[MAX_PATH];
    DWORD len = GetModuleFileNameW(self, path, MAX_PATH);

    if (len > 0 && len < MAX_PATH) {
        DWORD directory_len = 0;

        for (DWORD i = len; i > 0; --i) {
            if (path[i - 1] == L'\\' || path[i - 1] == L'/') {
                directory_len = i;
                break;
            }
        }

        if (directory_len > 0) {
            DWORD optiscaler_len = lstrlenW(optiscaler_name);

            if (directory_len + optiscaler_len < MAX_PATH) {
                path[directory_len] = L'\0';
                lstrcpyW(path + directory_len, optiscaler_name);

                if (LoadLibraryW(path) != NULL) {
                    return;
                }
            }
        }
    }

    LoadLibraryW(optiscaler_name);
}

BOOL WINAPI DllMain(HINSTANCE self, DWORD reason, LPVOID reserved) {
    (void)reserved;

    if (reason == DLL_PROCESS_ATTACH) {
        DisableThreadLibraryCalls(self);
        load_optiscaler_next_to_proxy(self);
    }

    return TRUE;
}
