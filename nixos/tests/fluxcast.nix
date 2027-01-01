{ lib, ... }:
{
  name = "fluxcast";
  meta.maintainers = [ lib.maintainers.kpbaks ];

  nodes.machine =
    { pkgs, ... }:
    {
      users.users.alice = {
        isNormalUser = true;
        linger = true;
        uid = 1000;
      };

      services.fluxcast = {
        enable = true;
        package = pkgs.writeShellScriptBin "fake-fluxcast" ''
          printf '%s\n' "$#" "$@" > "$XDG_RUNTIME_DIR/fluxcast-test-args.tmp"
          ${pkgs.coreutils}/bin/mv "$XDG_RUNTIME_DIR/fluxcast-test-args.tmp" "$XDG_RUNTIME_DIR/fluxcast-test-args"
          exec ${pkgs.coreutils}/bin/sleep infinity
        '';
      };
    };

  testScript =
    { nodes, ... }:
    let
      package = nodes.machine.services.fluxcast.package;
    in
    ''
      machine.wait_for_unit("multi-user.target")
      machine.wait_until_succeeds("systemctl is-active --quiet user@1000.service")
      assert machine.succeed("readlink -e /run/current-system/sw/bin/fake-fluxcast") == machine.succeed("readlink -e ${lib.getExe package}")
      machine.fail("test -e /run/user/1000/fluxcast-test-args")
      assert machine.get_unit_property("fluxcast.service", "ActiveState", "alice") == "inactive"
      assert machine.get_unit_property("fluxcast.service", "Restart", "alice") == "on-failure"
      assert "graphical-session.target" in machine.get_unit_property("fluxcast.service", "PartOf", "alice").split()
      assert "graphical-session.target" in machine.get_unit_property("fluxcast.service", "After", "alice").split()
      assert "fluxcast.service" in machine.get_unit_property("graphical-session.target", "Wants", "alice").split()

      status, output = machine.systemctl("start nixos-fake-graphical-session.target", "alice")
      assert status == 0, output
      machine.wait_for_unit("fluxcast.service", "alice")
      machine.wait_until_succeeds("test -f /run/user/1000/fluxcast-test-args")
      machine.succeed("test \"$(cat /run/user/1000/fluxcast-test-args)\" = $'1\\n--tray'")

      status, output = machine.systemctl("stop nixos-fake-graphical-session.target", "alice")
      assert status == 0, output
      assert machine.get_unit_property("fluxcast.service", "ActiveState", "alice") == "inactive"
    '';
}
