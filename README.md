# Netstrike for Godot 4

A soccer net that dents at the ball's impact point, sends ripples across the cords and settles back into shape. A vertex shader handles up to eight overlapping hits without a rigid body at every knot.

**[Download the full Godot project (.zip)](https://github.com/TrentSterling/netstrike/archive/refs/heads/main.zip)** · [Try the Three.js web demo](https://netstrike-tront.trentster222.chatgpt.site)

| What you want | What to grab |
| --- | --- |
| Run the demo | Download the ZIP above. Everything is included. |
| Add ripples to an existing goal | Copy the [netstrike folder](netstrike/) from the ZIP. It contains just two files. |
| Write your own hit handler | [Shader only](https://raw.githubusercontent.com/TrentSterling/netstrike/main/netstrike/net_ripple.gdshader) · [GDScript reference](https://raw.githubusercontent.com/TrentSterling/netstrike/main/netstrike/net_ripple.gd) |

If a raw file opens as text, use **Save As** and keep the original extension. The shader needs a script to send hit data. For the quickest setup, keep both files together. The web demo runs separately and may require access to the hosted site.

## Run the Godot demo

Extract the ZIP. In Godot 4's Project Manager, choose **Import**, select the extracted `project.godot`, open it and press **F5**. No plugins required.

| Input | Action |
| --- | --- |
| Left click the back panel | Trigger a hit under the cursor |
| Space | Send eight hits in one frame |
| C | Switch between front and side views |
| P | Toggle Punchy and Classic |
| S | Toggle quarter speed |

The Godot demo sends impact events directly. The web demo also shows a ball in flight.

## Drop into your project

1. Copy the netstrike folder into your project. Attach net_ripple.gd to a MeshInstance3D containing only the flexible net. Leave rigid posts separate. The script installs an independent ShaderMaterial per goal.
2. For Inspector tuning, assign a ShaderMaterial using net_ripple.gdshader as Material Override before running. The script duplicates it on startup. Other override materials will be replaced at runtime. The shader draws unlit cords. For an alpha-cutout net, set cord_mask to your RGBA texture and turn on use_mask. A bare plane otherwise renders solid.
3. Use a subdivided mesh, roughly 6–12 cm between vertices at metre scale. A four-corner quad cannot ripple. Apply scale before export. Paint vertex red 0 at fixed knots, 1 on free cords, with a short gradient between. White defaults to free. If your mesh uses red for unrelated data, disable use_vertex_pins. The demo generates the mesh and pin mask in demo.gd.
4. Keep your ball and simple collision shapes in Jolt. On initial contact call this from your existing gameplay code, after the net is ready.

    $Goal/Net.hit(world_contact_point, incoming_world_velocity)

Replace `$Goal/Net` with the path to your scripted mesh. Use the contact point on the resting net, not the ball center. Capture velocity before bounce. If using a trigger, project onto the resting panel. Trigger once per entry, not on every physics tick. An Area3D alone will not stop the ball. Apply your usual catch, rebound or scoring logic separately. A moving goal should use velocity relative to the goal.

Optional third argument overrides strength from 0 to 2. Default is speed / 17 m/s, capped at 2. Both inputs are world space. The script converts to mesh space, including rotated goals. One mesh unit should equal one metre.

## Tuning

| Preset | Strength | Speed (m/s) | Damping (1/s) | Frequency (Hz) |
| --- | ---: | ---: | ---: | ---: |
| Punchy (demo default) | 2 | 4.6 | 6 | 4 |
| Classic | 1 | 6 | 2.7 | 2.1 |

The newest eight events win. Each event stores a point, timestamp, direction and strength. The controller updates one clock while active, then sleeps six seconds after the last hit. No per-knot CPU updates. Vertex cost scales with mesh density and active slots. Distance is straight-line through space, so nearby folded panels can react together. This effect does not move collision geometry or simulate sustained ball contact.

## Using the shader alone

Set `active_count` from 0 to 8. Supply two arrays of eight vec4s. Each `hits[i]` holds a local position in xyz and an impact time in w. Each `pushes[i]` holds a normalized local direction in xyz and strength in w. Update `elapsed` in seconds on the same clock as the impact times. Clear the count when idle.

## Verification

Run `godot --headless --script check.gd` from the project root. The Godot 4.8 smoke test checks the burst count, world-to-local conversion and idle reset. Check the rendered effect separately with F5.
