# W06 | Readable North Lane ingress

The opening battlefield displays NORTH ENTRY and the distance to the gate, plus two direction triangles on the actual road. The sign follows the start of the native Path3D, measures the transformed baked route rather than its endpoint-to-endpoint chord, and refreshes when the curve changes. It hides in Cinema and returns in tactical view. The visual reads by both shape and words rather than hue, and nothing in the display changes navigation.

Godot 4.5.1: `--headless --path . --script tests/test_ingress_world.gd` verifies the mounted marker, route alignment, 29 m display, cinema visibility transitions, and recalculation to 32 m from an edited path. W01, W03, W04 and W05 checks also passed. The 1280×720 tactical startup render was inspected and the text, two arrows, four pads, and gate are visible. This does not yet launch enemies on the route.
