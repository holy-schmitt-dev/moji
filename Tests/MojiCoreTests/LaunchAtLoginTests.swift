import Foundation
import Testing
@testable import MojiCore

private struct FakeError: Error {}

private final class FakeLoginItemService: LoginItemService {
    var status: LoginItemStatus
    var failRegister = false
    var failUnregister = false
    private(set) var registerCalls = 0
    private(set) var unregisterCalls = 0

    init(status: LoginItemStatus) {
        self.status = status
    }

    func register() throws {
        registerCalls += 1
        if failRegister { throw FakeError() }
        status = .enabled
    }

    func unregister() throws {
        unregisterCalls += 1
        if failUnregister { throw FakeError() }
        status = .notRegistered
    }
}

private let key = LaunchAtLogin.preferenceKey

struct LaunchAtLoginTests {
    @Test func firstLaunchTurnsOnAndRegisters() {
        withTemporaryDefaults { defaults in
            let service = FakeLoginItemService(status: .notRegistered)
            let result = LaunchAtLogin(defaults: defaults, service: service).reconcile()
            #expect(result)
            #expect(defaults.object(forKey: key) as? Bool == true)
            #expect(service.registerCalls == 1)
            #expect(service.status == .enabled)
        }
    }

    @Test func onAndRegisteredDoesNothing() {
        withTemporaryDefaults { defaults in
            defaults.set(true, forKey: key)
            let service = FakeLoginItemService(status: .enabled)
            #expect(LaunchAtLogin(defaults: defaults, service: service).reconcile())
            #expect(service.registerCalls == 0)
            #expect(service.unregisterCalls == 0)
        }
    }

    @Test func onAndNotRegisteredRegisters() {
        withTemporaryDefaults { defaults in
            defaults.set(true, forKey: key)
            let service = FakeLoginItemService(status: .notRegistered)
            #expect(LaunchAtLogin(defaults: defaults, service: service).reconcile())
            #expect(service.registerCalls == 1)
            #expect(service.status == .enabled)
        }
    }

    @Test func onAndAwaitingApprovalDoesNotRegisterAgain() {
        withTemporaryDefaults { defaults in
            defaults.set(true, forKey: key)
            let service = FakeLoginItemService(status: .requiresApproval)
            #expect(LaunchAtLogin(defaults: defaults, service: service).reconcile())
            #expect(service.registerCalls == 0)
        }
    }

    @Test func offAndRegisteredUnregisters() {
        withTemporaryDefaults { defaults in
            defaults.set(false, forKey: key)
            let service = FakeLoginItemService(status: .enabled)
            #expect(LaunchAtLogin(defaults: defaults, service: service).reconcile() == false)
            #expect(service.unregisterCalls == 1)
            #expect(service.status == .notRegistered)
            #expect(defaults.object(forKey: key) as? Bool == false)
        }
    }

    @Test func offAndNotRegisteredStaysOff() {
        withTemporaryDefaults { defaults in
            defaults.set(false, forKey: key)
            let service = FakeLoginItemService(status: .notRegistered)
            let launchAtLogin = LaunchAtLogin(defaults: defaults, service: service)
            #expect(launchAtLogin.reconcile() == false)
            #expect(launchAtLogin.reconcile() == false)
            #expect(service.registerCalls == 0)
            #expect(service.unregisterCalls == 0)
            #expect(defaults.object(forKey: key) as? Bool == false)
        }
    }

    @Test func togglingUpdatesPreferenceAndRegistration() {
        withTemporaryDefaults { defaults in
            let service = FakeLoginItemService(status: .enabled)
            let launchAtLogin = LaunchAtLogin(defaults: defaults, service: service)
            #expect(launchAtLogin.setEnabled(false) == false)
            #expect(service.status == .notRegistered)
            #expect(launchAtLogin.isEnabled == false)
            #expect(launchAtLogin.setEnabled(true))
            #expect(service.status == .enabled)
            #expect(launchAtLogin.isEnabled)
        }
    }

    @Test func failedRegisterLeavesPreferenceOff() {
        withTemporaryDefaults { defaults in
            let service = FakeLoginItemService(status: .notRegistered)
            service.failRegister = true
            let launchAtLogin = LaunchAtLogin(defaults: defaults, service: service)
            #expect(launchAtLogin.setEnabled(true) == false)
            #expect(launchAtLogin.isEnabled == false)
            #expect(defaults.object(forKey: key) as? Bool == false)
        }
    }

    @Test func failedRegisterOnFirstLaunchLeavesPreferenceOff() {
        withTemporaryDefaults { defaults in
            let service = FakeLoginItemService(status: .notRegistered)
            service.failRegister = true
            #expect(LaunchAtLogin(defaults: defaults, service: service).reconcile() == false)
            #expect(defaults.object(forKey: key) as? Bool == false)
        }
    }

    @Test func failedUnregisterLeavesPreferenceOn() {
        withTemporaryDefaults { defaults in
            let service = FakeLoginItemService(status: .enabled)
            service.failUnregister = true
            let launchAtLogin = LaunchAtLogin(defaults: defaults, service: service)
            #expect(launchAtLogin.setEnabled(false))
            #expect(launchAtLogin.isEnabled)
        }
    }
}
