#import <Foundation/Foundation.h>
#import <CoreWLAN/CoreWLAN.h>

static void print_usage(const char *program_name) {
    fprintf(stderr, "Usage: %s --check [interface]\n", program_name);
    fprintf(stderr, "       %s disconnect [interface]\n", program_name);
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc < 2) {
            print_usage(argv[0]);
            return 2;
        }

        NSString *command = [NSString stringWithUTF8String:argv[1]];
        NSString *interfaceName = argc >= 3
            ? [NSString stringWithUTF8String:argv[2]]
            : nil;

        CWWiFiClient *client = [CWWiFiClient sharedWiFiClient];
        CWInterface *interface = interfaceName != nil
            ? [client interfaceWithName:interfaceName]
            : [client interface];

        if (interface == nil) {
            fprintf(stderr, "Wi-Fi interface not found: %s\n",
                    interfaceName != nil ? interfaceName.UTF8String : "default");
            return 1;
        }

        if ([command isEqualToString:@"--check"]) {
            printf("CoreWLAN helper: ready (%s)\n",
                   interface.interfaceName.UTF8String);
            return 0;
        }

        if ([command isEqualToString:@"disconnect"]) {
            [interface disassociate];
            printf("✓ Disconnected from %s.\n",
                   interface.interfaceName.UTF8String);
            return 0;
        }

        print_usage(argv[0]);
        return 2;
    }
}
