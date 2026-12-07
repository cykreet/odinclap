package draft

imports "../.."


// Add to clap_plugin_descriptor.features to mark a plugin built for hardware, so a
// launcher on a device can list those first.
CLAP_PLUGIN_FEATURE_EMBEDDED_HARDWARE :: "embedded-hardware"

// Display APIs, see -- Displays --. Every host supports pixels/2 on a GRAPHIC display.
CLAP_EMBEDDED_HARDWARE_DISPLAY_API_PIXELS :: "pixels/2"

// Keys for get_property(). The colour of the case, "#rrggbb"; asked of a panel, the
// colour of that panel, e.g. an expander in a colour of its own.
CLAP_EMBEDDED_HARDWARE_PROPERTY_HOUSING_COLOR :: "housing_color"

/* -- Devices -- */
clap_embedded_hardware_device_flags :: enum u32 {
	// The host runs inside this device: a pedal, a desk, a handheld. At most one device
	// has it, and suspend() and request_quit() are about it.
	HOST      = 1,

	// The device can be attached or removed while the plugin runs, e.g. a controller on
	// USB. See hardware_changed and RESET.
	REMOVABLE = 2,
}

// Every field but id, flags and product may be "" when the host does not know it; a
// generic USB pad may have no more than a product name.
clap_embedded_hardware_device_info :: struct {
	// See identity at the top
	id: clap_id,

	// clap_embedded_hardware_device_flags
	flags: u32,

	// For display, never "", e.g. "Demo Box", "RG29XX Plus", "USB Gamepad"
	product: [256]i8,

	// For display, e.g. "Example Audio", "RetroHandheld Inc."
	vendor: [256]i8,

	// Reverse DNS, stable for every unit of this model, e.g. "com.example.demobox"; ""
	// if the host cannot tell the model.
	model_id: [256]i8,

	// The processor, for a plugin which tunes itself to it, e.g. "Allwinner H700". Only
	// meaningful with DEVICE_HOST.
	chip: [256]i8,

	// This unit's serial number
	serial: [256]i8,

	// Free form
	hardware_revision: [256]i8,
	firmware_version:  [256]i8,
	reserved:          [4]u32,
}

// Every field but id, flags and product may be "" when the host does not know it; a
// generic USB pad may have no more than a product name.
clap_embedded_hardware_device_info_t :: clap_embedded_hardware_device_info

/* -- Panels -- */
clap_embedded_hardware_panel_flags :: enum u32 {
	// The panel can be attached or removed while its device stays: an expander, a game
	// controller plugged into a handheld. See hardware_changed and RESET.
	REMOVABLE   = 1,

	// The host does not know the panel's size or where its controls are, e.g. a generic
	// USB pad; sizes and positions on it are 0, and roles are the way to find things.
	NO_GEOMETRY = 2,
}

// The face of the device's case a panel lies on, see faces at the top.
clap_embedded_hardware_face :: enum u32 {
	FRONT    = 0,
	BACK     = 1,
	TOP      = 2,
	BOTTOM   = 3,
	LEFT     = 4,
	RIGHT    = 5,

	// Not part of the case, e.g. a game controller on a cable or wireless; x_mm and
	// y_mm are 0.
	DETACHED = 6,
}

clap_embedded_hardware_panel_info :: struct {
	id:        clap_id,
	device_id: clap_id,

	// clap_embedded_hardware_panel_flags
	flags: u32,

	// clap_embedded_hardware_face
	face: u32,

	// For display, e.g. "Main", "Shoulder buttons", "Expander", "8BitDo SN30 Pro".
	name: [256]i8,

	// The panel's size
	width_mm:  f64,
	height_mm: f64,

	// Where the panel's top left corner sits on its face of the device, in the same
	// orientation as the panel's own coordinates.
	x_mm:     f64,
	y_mm:     f64,
	reserved: [4]u32,
}

clap_embedded_hardware_panel_info_t :: clap_embedded_hardware_panel_info

/* -- Elements -- */
clap_embedded_hardware_element_kind :: enum u32 {
	// Inputs
	
	// A push button; see MOMENTARY/LATCHING, VELOCITY, PRESSURE, ANALOG. Sends BUTTON,
	// and VALUE with PRESSURE or ANALOG. Details: CONTINUOUS with PRESSURE or ANALOG.
	BUTTON        = 0,

	// A switch with fixed positions, 2 for a toggle, a lid or a headphone jack. Sends
	// SWITCH. Details: SWITCH.
	SWITCH        = 1,

	// An absolute rotary control, a potentiometer. Sends VALUE. Details: CONTINUOUS.
	POT           = 2,

	// An absolute linear control. Sends VALUE. Details: CONTINUOUS.
	FADER         = 3,

	// An endless relative rotary control. Sends DELTA; its push switch, if PUSHABLE, is a
	// BUTTON whose parent is the encoder. Details: ENCODER.
	ENCODER       = 4,

	// A touch sensitive strip, one finger; sends VALUE for the position and TOUCH.
	// Details: CONTINUOUS.
	TOUCH_STRIP   = 5,

	// An expression pedal, usually through a jack. Sends VALUE. Details: CONTINUOUS.
	PEDAL         = 6,

	// An analog stick, springing back to its centre. Sends AXIS; its click is a BUTTON
	// whose parent is the stick. Details: AXES.
	STICK         = 7,

	// A touch screen or pad. Sends TOUCH_POINT. One laid over a display has that display
	// as its parent. Details: TOUCH_SURFACE.
	TOUCH_SURFACE = 8,

	// An accelerometer or gyroscope, see its role. Sends MOTION. Details: AXES.
	MOTION        = 9,

	// Outputs
	
	// A single LED. Takes PIXELS. Details: LIGHT.
	LED           = 64,

	// LEDs on an arc. Takes PIXELS. Details: LIGHT.
	LED_RING      = 65,

	// LEDs on a line through the element's centre, along its width and turned by
	// rotation_deg; pixel 0 is at the left end before rotation. Takes PIXELS. Details:
	// LIGHT.
	LED_STRIP     = 66,

	// A display. Takes TEXT, or is drawn through display_open. Details: DISPLAY.
	DISPLAY       = 67,

	// A vibration motor. Takes RUMBLE. Details: RUMBLE.
	RUMBLE        = 68,
}

clap_embedded_hardware_shape :: enum u32 {
	RECT  = 0,

	// An ellipse inscribed in the bounding box; a circle when width equals height.
	ROUND = 1,
}

clap_embedded_hardware_element_flags :: enum u32 {
	// BUTTON: pressed for as long as it is held. The default.
	MOMENTARY    = 1,

	// BUTTON: mechanically stays down until pressed again
	LATCHING     = 2,

	// BUTTON: velocity in BUTTON events is meaningful
	VELOCITY     = 4,

	// BUTTON: the element reports pressure while held, as VALUE events.
	PRESSURE     = 8,

	// Any input: the element senses a finger on it and sends TOUCH, e.g. a
	// capacitive knob.
	TOUCH_SENSE  = 16,

	// POT, FADER: the device can move it. There is no way to ask it to; the flag tells
	// the plugin that the control may move under its own power.
	MOTORIZED    = 32,

	// POT, ENCODER: clicks into detents, see the CONTINUOUS and ENCODER details.
	DETENTED     = 64,

	// POT, FADER: has a single notch in the centre of its travel, which the user feels,
	// near VALUE 0.5. The host reports the raw reading, as for a stick: it does not snap
	// values in the notch to 0.5, and a plugin which wants a dead zone applies its own.
	CENTER_NOTCH = 128,

	// BUTTON: an analog trigger. Sends VALUE, 0 released to 1 fully pulled, over its
	// whole travel, and BUTTON press and release at a threshold the host chooses.
	ANALOG       = 256,

	// Any element: the host also acts on it, e.g. menu + volume for brightness, a
	// charging light. Inputs are still delivered and outputs still taken, but the host
	// may override an output, and a plugin should not bind critical actions to an input.
	HOST_SHARED  = 512,

	// Any element: its position is unknown, see PANEL_NO_GEOMETRY; x, y, width,
	// height and rotation are 0.
	NO_GEOMETRY  = 1024,

	// ENCODER, POT, STICK: the control can be pushed. The push switch is a BUTTON element
	// of its own with this element as parent_id, which has the id and sends the events;
	// the flag says it is there without searching the list. A host sets the flag exactly
	// when it lists that BUTTON.
	PUSHABLE     = 2048,
}

// Where a print sits, as the user faces the panel.
clap_embedded_hardware_label_position :: enum u32 {
	// Unknown, or no print
	UNKNOWN = 0,

	// On the control itself, e.g. a letter on a face button.
	ON      = 1,
	BELOW   = 2,
	ABOVE   = 3,
	LEFT    = 4,
	RIGHT   = 5,
}

// What every element has. What only some kinds have is in its details.
clap_embedded_hardware_element_info :: struct {
	id:       clap_id,
	panel_id: clap_id,

	// The element this one is part of, e.g. the encoder an LED ring surrounds, the
	// stick a click belongs to, the knob a scribble display labels; CLAP_INVALID_ID
	// if none.
	parent_id: clap_id,

	// clap_embedded_hardware_element_kind
	kind: u32,

	// What the element is on any device: an input_role for inputs, an output_role for
	// outputs; CLAP_EMBEDDED_HARDWARE_NO_ROLE if none.
	role: u32,

	// clap_embedded_hardware_element_flags
	flags: u32,

	// The centre of the element on its panel, and its bounding box before rotation.
	x_mm:      f64,
	y_mm:      f64,
	width_mm:  f64,
	height_mm: f64,

	// Clockwise, about the centre
	rotation_deg: f64,

	// clap_embedded_hardware_shape
	shape: u32,

	// clap_embedded_hardware_label_position
	label_position: u32,

	// What is printed on or next to the element, "" if nothing.
	label: [256]i8,

	// A secondary print, typically a shift function, "" if none.
	alt_label: [256]i8,

	// The colour of the print, e.g. a green "A"; alpha 0 if plain or unknown.
	label_color: clap_color_t,

	// The colour of the control itself, e.g. a red record button; alpha 0 if unknown.
	cap_color: clap_color_t,
	reserved:  [4]u32,
}

// What every element has. What only some kinds have is in its details.
clap_embedded_hardware_element_info_t :: clap_embedded_hardware_element_info

// What get_element_detail() reads; each kind says which it has.
clap_embedded_hardware_detail_type :: enum u32 {
	// clap_embedded_hardware_detail_switch
	SWITCH        = 0,

	// clap_embedded_hardware_detail_continuous
	CONTINUOUS    = 1,

	// clap_embedded_hardware_detail_encoder
	ENCODER       = 2,

	// clap_embedded_hardware_detail_axes
	AXES          = 3,

	// clap_embedded_hardware_detail_touch_surface
	TOUCH_SURFACE = 4,

	// clap_embedded_hardware_detail_light
	LIGHT         = 5,

	// clap_embedded_hardware_detail_display
	DISPLAY       = 6,

	// clap_embedded_hardware_detail_rumble
	RUMBLE        = 7,
}

// Starts every detail; cast to the struct type names.
clap_embedded_hardware_detail_header :: struct {
	// The bytes the host filled, header included
	size: u32,

	// clap_embedded_hardware_detail_type
	type: u32,
}

// Starts every detail; cast to the struct type names.
clap_embedded_hardware_detail_header_t :: clap_embedded_hardware_detail_header

clap_embedded_hardware_detail_switch :: struct {
	header: clap_embedded_hardware_detail_header_t,

	// At least 2; SWITCH events carry 0..position_count-1
	position_count: u32,
	reserved:       [4]u32,
}

clap_embedded_hardware_detail_switch_t :: clap_embedded_hardware_detail_switch

// POT, FADER, PEDAL, TOUCH_STRIP, and BUTTON with PRESSURE or ANALOG
clap_embedded_hardware_detail_continuous :: struct {
	header: clap_embedded_hardware_detail_header_t,

	// Distinct values the device reads over the travel, 0 if unknown
	resolution: u32,

	// POT with DETENTED: the detents over the travel. 0 otherwise.
	detent_count: u32,
	reserved:     [4]u32,
}

// POT, FADER, PEDAL, TOUCH_STRIP, and BUTTON with PRESSURE or ANALOG
clap_embedded_hardware_detail_continuous_t :: clap_embedded_hardware_detail_continuous

clap_embedded_hardware_detail_encoder :: struct {
	header: clap_embedded_hardware_detail_header_t,

	// DELTA steps per revolution, the detents with DETENTED; 0 if unknown.
	steps_per_revolution: u32,
	reserved:             [4]u32,
}

clap_embedded_hardware_detail_encoder_t :: clap_embedded_hardware_detail_encoder

// STICK, MOTION
clap_embedded_hardware_detail_axes :: struct {
	header: clap_embedded_hardware_detail_header_t,

	// STICK: 2, x and y. MOTION: 3.
	axis_count: u32,
	reserved:   [4]u32,
}

// STICK, MOTION
clap_embedded_hardware_detail_axes_t :: clap_embedded_hardware_detail_axes

clap_embedded_hardware_detail_touch_surface :: struct {
	header: clap_embedded_hardware_detail_header_t,

	// The most fingers it tracks at once
	max_touch_points: u32,
	reserved:         [4]u32,
}

clap_embedded_hardware_detail_touch_surface_t :: clap_embedded_hardware_detail_touch_surface

clap_embedded_hardware_color_model :: enum u32 {
	// A single colour, native_color, at brightness_steps levels
	MONO    = 0,

	// Two dies, typically red and green, which together make an amber.
	BICOLOR = 1,

	// Full colour
	RGB     = 2,
}

// LED, LED_RING, LED_STRIP
clap_embedded_hardware_detail_light :: struct {
	header: clap_embedded_hardware_detail_header_t,

	// clap_embedded_hardware_color_model
	color_model: u32,

	// The colour of a MONO LED when fully lit; alpha is unused.
	native_color: clap_color_t,

	// Distinct brightness levels per colour channel, 2 for plain on/off.
	brightness_steps: u32,

	// LED: 1. LED_RING, LED_STRIP: the number of LEDs.
	pixel_count: u32,

	// LED_RING: where pixel 0 sits, in degrees clockwise from 12 o'clock, and how far
	// the ring runs, clockwise, to the centre of the last pixel. A full ring of n
	// pixels starting at the top has 0 and 360 * (n - 1) / n. 0 otherwise.
	arc_start_deg: f64,
	arc_sweep_deg: f64,
	reserved:      [4]u32,
}

// LED, LED_RING, LED_STRIP
clap_embedded_hardware_detail_light_t :: clap_embedded_hardware_detail_light

clap_embedded_hardware_display_kind :: enum u32 {
	// A character display: width columns by height rows. Takes TEXT.
	TEXT    = 1,

	// A pixel display: width x height pixels. Takes TEXT, or the plugin's own pixels
	// through display_open.
	GRAPHIC = 2,
}

// The colours a display can show natively. The plugin draws pixels/2 in XRGB8888
// whatever this says, and the host converts.
clap_embedded_hardware_display_color_format :: enum u32 {
	// TEXT displays, and unknown
	NONE     = 0,

	// On or off, in native_color, e.g. a monochrome OLED.
	MONO1    = 1,

	// 256 levels of native_color
	GRAY8    = 2,

	// 16 bit colour, 5 bits red, 6 green, 5 blue.
	RGB565   = 3,

	// 32 bit native endian 0xXXRRGGBB, as DRM_FORMAT_XRGB8888; X is ignored.
	XRGB8888 = 4,
}

clap_embedded_hardware_detail_display :: struct {
	header: clap_embedded_hardware_detail_header_t,

	// clap_embedded_hardware_display_kind
	display_kind: u32,

	// TEXT: columns and rows. GRAPHIC: pixels, as the user sees the display; the host
	// hides any rotation the panel is mounted with.
	width:  u32,
	height: u32,

	// clap_embedded_hardware_display_color_format
	color_format: u32,

	// MONO1, GRAY8: the colour when fully lit; alpha is unused.
	native_color: clap_color_t,
	reserved:     [5]u32,
}

clap_embedded_hardware_detail_display_t :: clap_embedded_hardware_detail_display

clap_embedded_hardware_detail_rumble :: struct {
	header: clap_embedded_hardware_detail_header_t,

	// Distinct intensities, 2 for plain on/off.
	intensity_steps: u32,
	reserved:        [4]u32,
}

clap_embedded_hardware_detail_rumble_t :: clap_embedded_hardware_detail_rumble

// What an input is on any device. Face buttons are named by position, not by printed letter,
// because the letters move between layouts: most handhelds use the SNES layout (A east, B south)
// while Xbox style devices put A south. The print is in label.
clap_embedded_hardware_input_role :: enum u32 {
	// D-pad
	DPAD_UP         = 0,
	DPAD_DOWN       = 1,
	DPAD_LEFT       = 2,
	DPAD_RIGHT      = 3,

	// Face buttons, by position in the diamond
	FACE_SOUTH      = 16,
	FACE_EAST       = 17,
	FACE_WEST       = 18,
	FACE_NORTH      = 19,

	// Six-button layouts (Saturn / Mega Drive style C and Z).
	FACE_EXTRA_1    = 20,
	FACE_EXTRA_2    = 21,

	// Shoulders and triggers; L2 and R2 may be ANALOG.
	L1              = 32,
	R1              = 33,
	L2              = 34,
	R2              = 35,

	// Rear grip buttons or paddles
	BACK_L1         = 36,
	BACK_R1         = 37,
	BACK_L2         = 38,
	BACK_R2         = 39,

	// STICK elements; their clicks (L3 / R3) are BUTTONs with the stick as parent.
	STICK_L         = 48,
	STICK_R         = 49,
	STICK_L_CLICK   = 50,
	STICK_R_CLICK   = 51,

	// System buttons
	START           = 64,
	SELECT          = 65,
	MENU            = 66, // Menu, home, guide, "M"
	FUNCTION        = 67, // A second system button, "F", "FN"

	// POWER, VOLUME_UP and VOLUME_DOWN are always HOST_SHARED, see the top.
	POWER           = 68,

	// A reset button the plugin can read; a hard reset which cuts the power never
	// reaches the plugin and is not listed.
	RESET           = 69,
	VOLUME_UP       = 70,
	VOLUME_DOWN     = 71,

	// SWITCHes with 2 positions, sensing rather than played: position 1 is engaged.
	LID             = 80, // 1 = lid closed
	HEADPHONES      = 81, // 1 = plug inserted
	FUNCTION_SWITCH = 82, // Two position slider, 1 = on

	// Surfaces and sensors
	TOUCHSCREEN     = 96,
	ACCELEROMETER   = 97,
	GYROSCOPE       = 98,
}

// What an output is on any device
clap_embedded_hardware_output_role :: enum u32 {
	// The only motor, or the heavy low frequency one of a pair.
	RUMBLE       = 1024,

	// The light high frequency motor of a pair.
	RUMBLE_HIGH  = 1025,

	// Power / charge / notification light
	LED_STATUS   = 1040,

	// Rings around the sticks, LED_RINGs with the stick as parent.
	LED_STICK_L  = 1041,
	LED_STICK_R  = 1042,

	// Light bar on a game controller
	LED_LIGHTBAR = 1043,

	// A lit logo or emblem on the case, often also a power or charge light, then
	// HOST_SHARED; label holds the logo's text, if it has any.
	LED_LOGO     = 1044,

	// The device's main screen, a DISPLAY
	SCREEN       = 1072,
}

// These types overlap the core event types (BUTTON is NOTE_ON's 0), so test
// header.space_id before header.type on every event; see checking spaces at the top.
//
// Common to every event in this space:
// - header.space_id is the id the event registry gives for CLAP_EXT_EMBEDDED_HARDWARE
// - header.time is the sample offset in process(), and 0 on the main thread
// - input events have CLAP_EVENT_IS_LIVE in header.flags when a finger made them now,
//   and not when they replay state after a RESET or answer get_input_state
// - input events carry timestamp_ns, see get_time_ns.
clap_embedded_hardware_event_type :: enum u32 {
	// Inputs
	
	// clap_embedded_hardware_event_button
	BUTTON      = 0,

	// clap_embedded_hardware_event_switch
	SWITCH      = 1,

	// clap_embedded_hardware_event_value
	VALUE       = 2,

	// clap_embedded_hardware_event_delta; no state, get_input_state returns false
	DELTA       = 3,

	// clap_embedded_hardware_event_touch
	TOUCH       = 4,

	// clap_embedded_hardware_event_axis, from a STICK
	AXIS        = 5,

	// clap_embedded_hardware_event_axis, from a MOTION sensor; apart from AXIS
	// so a plugin can leave out a high rate stream.
	MOTION      = 6,

	// clap_embedded_hardware_event_touch_point, from a TOUCH_SURFACE; one event per
	// finger, so get_input_state returns false and fingers come only as events.
	TOUCH_POINT = 7,

	// clap_embedded_hardware_event_reset; delivered to every thread which gets
	// any event of the panel, whatever the routing says.
	RESET       = 8,

	// clap_embedded_hardware_event_focus; delivered as RESET is
	FOCUS       = 9,

	// Outputs
	
	// clap_embedded_hardware_event_pixels
	PIXELS      = 16,

	// clap_embedded_hardware_event_rumble
	RUMBLE      = 17,

	// clap_embedded_hardware_event_text
	TEXT        = 18,
}

clap_embedded_hardware_event_button :: struct {
	header:     clap_event_header_t,
	element_id: clap_id,

	// 1 pressed, 0 released
	pressed:      u32,
	timestamp_ns: u64,

	// 0..1, on press; 1 for an element without VELOCITY and on release.
	velocity: f64,
}

clap_embedded_hardware_event_button_t :: clap_embedded_hardware_event_button

clap_embedded_hardware_event_switch :: struct {
	header:     clap_event_header_t,
	element_id: clap_id,

	// The position the switch is in, 0..position_count-1 of its SWITCH detail.
	selected_index: u32,
	timestamp_ns:   u64,
}

clap_embedded_hardware_event_switch_t :: clap_embedded_hardware_event_switch

clap_embedded_hardware_event_value :: struct {
	header:       clap_event_header_t,
	element_id:   clap_id,
	padding:      u32,
	timestamp_ns: u64,

	// 0..1: the left or bottom end of the travel is 0, a pot fully anti-clockwise is
	// 0, a released trigger is 0.
	value: f64,
}

clap_embedded_hardware_event_value_t :: clap_embedded_hardware_event_value

clap_embedded_hardware_event_delta :: struct {
	header:     clap_event_header_t,
	element_id: clap_id,

	// Positive is clockwise; in the encoder's steps, so a detented encoder sends one
	// per click. Accumulated if the device saw several since the last event.
	steps:        i32,
	timestamp_ns: u64,
}

clap_embedded_hardware_event_delta_t :: clap_embedded_hardware_event_delta

clap_embedded_hardware_event_touch :: struct {
	header:     clap_event_header_t,
	element_id: clap_id,

	// 1 a finger is on it, 0 it left.
	touched:      u32,
	timestamp_ns: u64,
}

clap_embedded_hardware_event_touch_t :: clap_embedded_hardware_event_touch

// Every axis of an input at once, so a stick moving diagonally is one event
// - STICK: [0] x, -1 left to +1 right; [1] y, -1 down to +1 up; centre calibrated,
//   no dead zone applied
// - MOTION, ACCELEROMETER: m/s^2, including gravity as phones report it, so a device
//   held upright and still reads about +9.81 on y; GYROSCOPE: rad/s, anti-clockwise
//   positive about each axis. [0] x right, [1] y up, [2] z out of the front
// Unused entries are 0. The host may coalesce consecutive moves of one input.
clap_embedded_hardware_event_axis :: struct {
	header:     clap_event_header_t,
	element_id: clap_id,

	// The element's axis_count
	axis_count:   u32,
	timestamp_ns: u64,
	values:       [3]f64,
}

// Every axis of an input at once, so a stick moving diagonally is one event
// - STICK: [0] x, -1 left to +1 right; [1] y, -1 down to +1 up; centre calibrated,
//   no dead zone applied
// - MOTION, ACCELEROMETER: m/s^2, including gravity as phones report it, so a device
//   held upright and still reads about +9.81 on y; GYROSCOPE: rad/s, anti-clockwise
//   positive about each axis. [0] x right, [1] y up, [2] z out of the front
// Unused entries are 0. The host may coalesce consecutive moves of one input.
clap_embedded_hardware_event_axis_t :: clap_embedded_hardware_event_axis

clap_embedded_hardware_touch_phase :: enum u32 {
	BEGIN = 0,
	MOVE  = 1,
	END   = 2,
}

// One finger on a TOUCH_SURFACE. Its x and y run 0..1 across the element, x right and y
// down; on a surface laid over a display they run across that display as the user sees
// it. A touch in progress may move outside 0..1.
clap_embedded_hardware_event_touch_point :: struct {
	header:     clap_event_header_t,
	element_id: clap_id,

	// Stable from BEGIN to END, reused afterwards
	touch_id:     u32,
	timestamp_ns: u64,

	// clap_embedded_hardware_touch_phase
	phase:   u32,
	padding: u32,
	x:       f64,
	y:       f64,
}

// One finger on a TOUCH_SURFACE. Its x and y run 0..1 across the element, x right and y
// down; on a surface laid over a display they run across that display as the user sees
// it. A touch in progress may move outside 0..1.
clap_embedded_hardware_event_touch_point_t :: clap_embedded_hardware_event_touch_point

// See RESET in the comment at the top.
clap_embedded_hardware_event_reset :: struct {
	header: clap_event_header_t,

	// The panel whose state to forget, CLAP_INVALID_ID for every panel of every device.
	// A panel no longer in the lists has been removed.
	panel_id:     clap_id,
	padding:      u32,
	timestamp_ns: u64,
}

// See RESET in the comment at the top.
clap_embedded_hardware_event_reset_t :: clap_embedded_hardware_event_reset

clap_embedded_hardware_event_focus :: struct {
	header: clap_event_header_t,

	// The panel, CLAP_INVALID_ID for every panel of every device
	panel_id: clap_id,

	// 1: the plugin's outputs on the panel are shown. 0: they may not be, for now.
	focused:      u32,
	timestamp_ns: u64,
}

clap_embedded_hardware_event_focus_t :: clap_embedded_hardware_event_focus

clap_embedded_hardware_pixels_mode :: enum u32 {
	// The event carries count colours, one per pixel.
	EACH = 0,

	// The event carries one colour for all count pixels; first = 0 and count =
	// UINT32_MAX set every pixel of the element.
	FILL = 1,
}

// Sets pixels first .. first + count - 1 of an LED, LED_RING or LED_STRIP; the rest
// keep their colour, and pixels beyond the element's pixel_count are ignored.
//
// The colours follow the struct in the same event, so header.size is
// CLAP_EMBEDDED_HARDWARE_PIXELS_SIZE(count) for EACH and
// CLAP_EMBEDDED_HARDWARE_PIXELS_SIZE(1) for FILL; a host reads no colour past
// header.size. There is no cap on count, but an out queue may refuse a large event,
// so a plugin keeps them to what it needs.
//
// Colours: alpha is the brightness, red/green/blue the colour. A MONO LED lights at
// alpha scaled by the brightest of red, green and blue, so 255,255,255,255 is fully on
// and 0,0,0,0 off for every model. A BICOLOR LED uses red and green.
clap_embedded_hardware_event_pixels :: struct {
	header:     clap_event_header_t,
	element_id: clap_id,
	first:      u32,
	count:      u32,

	// clap_embedded_hardware_pixels_mode
	mode: u32,
}

// Sets pixels first .. first + count - 1 of an LED, LED_RING or LED_STRIP; the rest
// keep their colour, and pixels beyond the element's pixel_count are ignored.
//
// The colours follow the struct in the same event, so header.size is
// CLAP_EMBEDDED_HARDWARE_PIXELS_SIZE(count) for EACH and
// CLAP_EMBEDDED_HARDWARE_PIXELS_SIZE(1) for FILL; a host reads no colour past
// header.size. There is no cap on count, but an out queue may refuse a large event,
// so a plugin keeps them to what it needs.
//
// Colours: alpha is the brightness, red/green/blue the colour. A MONO LED lights at
// alpha scaled by the brightest of red, green and blue, so 255,255,255,255 is fully on
// and 0,0,0,0 off for every model. A BICOLOR LED uses red and green.
clap_embedded_hardware_event_pixels_t :: clap_embedded_hardware_event_pixels

// Runs a RUMBLE element at intensity for duration_ms, replacing whatever it was doing.
// Intensity 0 or duration_ms 0 stops it; there is no "run forever". The host may clamp
// long durations. From process(), the host starts it at header.time as closely as the
// hardware allows.
clap_embedded_hardware_event_rumble :: struct {
	header:      clap_event_header_t,
	element_id:  clap_id,
	duration_ms: u32,

	// 0..1
	intensity: f64,
}

// Runs a RUMBLE element at intensity for duration_ms, replacing whatever it was doing.
// Intensity 0 or duration_ms 0 stops it; there is no "run forever". The host may clamp
// long durations. From process(), the host starts it at header.time as closely as the
// hardware allows.
clap_embedded_hardware_event_rumble_t :: clap_embedded_hardware_event_rumble

// The size in bytes, not characters, of a TEXT event's line: a UTF-8 string of up to
// 127 bytes plus its terminating zero.
CLAP_EMBEDDED_HARDWARE_TEXT_SIZE :: 128

// Sets one line of a display the host draws: any TEXT display, or a GRAPHIC one the
// plugin has not claimed. The line is replaced whole; the host cuts it at the
// display's width and shows what the device's characters or font can show. A line
// past the display's rows is ignored, and line UINT32_MAX clears every line.
clap_embedded_hardware_event_text :: struct {
	header:     clap_event_header_t,
	element_id: clap_id,
	line:       u32,

	// UTF-8, zero terminated
	text: [128]i8,
}

// Sets one line of a display the host draws: any TEXT display, or a GRAPHIC one the
// plugin has not claimed. The line is replaced whole; the host cuts it at the
// display's width and shows what the device's characters or font can show. A line
// past the display's rows is ignored, and line UINT32_MAX clears every line.
clap_embedded_hardware_event_text_t :: clap_embedded_hardware_event_text

// In pixels, x right and y down from the canvas's top left corner.
clap_embedded_hardware_rect :: struct {
	x:      u32,
	y:      u32,
	width:  u32,
	height: u32,
}

// In pixels, x right and y down from the canvas's top left corner.
clap_embedded_hardware_rect_t :: clap_embedded_hardware_rect

// pixels/2's surface in a frame: the host's buffer, valid only during display_render.
clap_embedded_hardware_pixels_surface :: struct {
	data:         rawptr,
	stride_bytes: u32,

	// clap_embedded_hardware_display_color_format: XRGB8888 in pixels/2
	color_format: u32,

	// 0: the contents are undefined, draw everything. n: the buffer holds the frame
	// presented n frames ago, so only what changed since needs redrawing.
	buffer_age: u32,

	// The room in damage, at least 1.
	damage_capacity: u32,

	// The plugin writes the rectangles which changed since the previous frame here and
	// their number in damage_count; 0 means the whole canvas. With more than
	// damage_capacity, it writes one rectangle around them all, or 0.
	damage:       ^clap_embedded_hardware_rect_t,
	damage_count: u32,
	reserved:     [3]u32,
}

// pixels/2's surface in a frame: the host's buffer, valid only during display_render.
clap_embedded_hardware_pixels_surface_t :: clap_embedded_hardware_pixels_surface

clap_embedded_hardware_display_config :: struct {
	// The API the host offers, a CLAP_EMBEDDED_HARDWARE_DISPLAY_API_ string or a
	// vendor's; the plugin compares it by value, as strcmp does.
	api: cstring,

	surface: struct #raw_union {
		ptr: rawptr,
	},

	// The display's size in pixels, as in its DISPLAY detail.
	width:  u32,
	height: u32,

	// Nominal refresh of the display
	refresh_rate_hz: f64,
	reserved:        [4]u32,
}

clap_embedded_hardware_display_config_t :: clap_embedded_hardware_display_config

clap_embedded_hardware_frame :: struct {
	// As in the config
	api: cstring,

	surface: struct #raw_union {
		// pixels/2
		pixels: ^clap_embedded_hardware_pixels_surface_t,
		ptr:    rawptr,
	},

	// Estimate of when this frame reaches the display, on the get_time_ns clock, for
	// animation.
	present_time_ns: u64,

	// As in the config
	width:    u32,
	height:   u32,
	reserved: [4]u32,
}

clap_embedded_hardware_frame_t :: clap_embedded_hardware_frame

clap_embedded_hardware_render_result :: enum u32 {
	// The frame is drawn; present it, or the damage of it.
	RENDERED  = 0,

	// Nothing differs from the previous frame; upload nothing.
	UNCHANGED = 1,

	// Drawing failed; keep the previous frame. The host may display_close a display
	// which keeps failing.
	FAILED    = 2,
}

/* -- The host side -- */
clap_host_embedded_hardware :: struct {
	// The devices shown to the plugin now.
	// [main-thread]
	count_devices: proc "c" (host: ^clap_host_t) -> u32,

	// [main-thread]
	get_device: proc "c" (host: ^clap_host_t, index: u32, info: ^clap_embedded_hardware_device_info_t) -> bool,

	// The panels of one device attached now.
	// [main-thread]
	count_panels: proc "c" (host: ^clap_host_t, device_id: clap_id) -> u32,

	// [main-thread]
	get_panel: proc "c" (host: ^clap_host_t, device_id: clap_id, index: u32, panel: ^clap_embedded_hardware_panel_info_t) -> bool,

	// The elements on one panel.
	// [main-thread]
	count_elements: proc "c" (host: ^clap_host_t, panel_id: clap_id) -> u32,

	// [main-thread]
	get_element: proc "c" (host: ^clap_host_t, panel_id: clap_id, index: u32, element: ^clap_embedded_hardware_element_info_t) -> bool,

	// One detail of an element, see details at the top. The plugin passes the struct
	// detail_type names and its size in capacity; the host fills up to capacity bytes,
	// header included, and zeroes the rest. Returns false for an unknown id, a detail
	// the element does not have or a capacity smaller than the struct in this header.
	// [main-thread]
	get_element_detail: proc "c" (host: ^clap_host_t, element_id: clap_id, detail_type: u32, detail: ^clap_embedded_hardware_detail_header_t, capacity: u32) -> bool,

	// Where an input is now, as the event of event_type a RESET would replay, header
	// included: the plugin passes that event's struct and its size in capacity. See
	// state at the top. Returns false for an unknown id, an output, an event type the
	// element does not send, DELTA and TOUCH_POINT, which have no single state, or a
	// capacity smaller than the event.
	// [main-thread]
	get_input_state: proc "c" (host: ^clap_host_t, element_id: clap_id, event_type: u16, state: ^clap_event_header_t, capacity: u32) -> bool,

	// The answers from clap_plugin_embedded_hardware.input_routing or
	// output_routing have changed; the host asks again for every input, output and
	// event type, then sends RESET where an input was routed away, and takes back an
	// output routed away.
	// [main-thread]
	routing_changed: proc "c" (host: ^clap_host_t),

	// Asks for a process_main_thread() call soon, e.g. to send a rumble or text from a
	// UI action. Wait-free.
	// [thread-safe]
	request_process_main_thread: proc "c" (host: ^clap_host_t),

	// Now, on the monotonic clock timestamp_ns and present_time_ns use, in nanoseconds:
	// CLOCK_MONOTONIC on Linux, the performance counter on Windows, Mach absolute time
	// on macOS. The clock does not advance while the device is suspended, so timestamps
	// and present_time_ns do not jump across a resume; a host whose platform clock does
	// advance subtracts the time spent suspended. Wait-free.
	// [thread-safe]
	get_time_ns: proc "c" (host: ^clap_host_t) -> u64,

	// Sets pixels first .. first + count - 1 of an output, as a PIXELS event in EACH
	// mode does, but from the main thread, whether or not the plugin is processing.
	// Returns false for an unknown id, an element without pixels or one the plugin has
	// not routed ROUTE_MAIN_THREAD in output_routing.
	// [main-thread]
	set_pixels: proc "c" (host: ^clap_host_t, element_id: clap_id, first: u32, count: u32, colors: ^clap_color_t) -> bool,

	// Asks for one display_render() of a display the plugin opened, at its next
	// refresh, for an API which renders on request, as pixels/2 does; calls before that
	// coalesce. Wait-free, so a meter can ask from the audio thread.
	// [thread-safe]
	display_request_frame: proc "c" (host: ^clap_host_t, display_id: clap_id),

	// Asks the host to end the plugin: back to a launcher, or off. The host tears the
	// plugin down through the usual CLAP lifecycle and may ask the user first, so the
	// plugin keeps running normally until then. The reason is shown to the user if the host
	// can, e.g. a crash message; null or "" for none.
	// [main-thread]
	request_quit: proc "c" (host: ^clap_host_t, reason: cstring),

	// A property of a device or of one panel, by id and key; see properties above.
	// Copies the value, UTF-8 and NUL terminated, into value, truncated to capacity
	// bytes, and returns its length without the NUL, as snprintf does, so a plugin can
	// ask again with a bigger buffer. Returns -1, with value "" if capacity allows, for
	// a key the host does not know or an unknown id.
	// [main-thread]
	get_property: proc "c" (host: ^clap_host_t, id: clap_id, key: cstring, value: cstring, capacity: u32) -> i32,

	// Whether the host can offer this API on a GRAPHIC display; always true for
	// CLAP_EMBEDDED_HARDWARE_DISPLAY_API_PIXELS. See -- Displays --
	// [main-thread]
	display_is_api_supported: proc "c" (host: ^clap_host_t, display_id: clap_id, api: cstring) -> bool,
}

/* -- The host side -- */
clap_host_embedded_hardware_t :: clap_host_embedded_hardware

/* -- The plugin side -- */
clap_embedded_hardware_routing :: enum u32 {
	// The events arrive in process()
	PROCESS     = 1,

	// The events arrive in process_main_thread(), on the main thread.
	MAIN_THREAD = 2,
}

clap_plugin_embedded_hardware :: struct {
	// Where to deliver one event type of one input element, as
	// clap_embedded_hardware_routing flags; 0 drops them, which also tells the
	// host the plugin does not use them for now. Asked after init() has returned, once
	// the plugin has asked the event registry for the space (typically in init(), which
	// is why the host waits for it to return), for every input and every
	// event type its kind sends (see each kind), and again after hardware_changed and
	// routing_changed.
	// [main-thread]
	input_routing: proc "c" (plugin: ^clap_plugin_t, element_id: clap_id, event_type: u16) -> u32,

	// Which threads the plugin sends one event type of one output element from, as
	// clap_embedded_hardware_routing flags; 0 leaves the output to the host. See
	// -- Output --. Asked when input_routing is, for every output and every event type
	// it takes (LED, LED_RING, LED_STRIP: PIXELS; RUMBLE: RUMBLE; DISPLAY: TEXT).
	// [main-thread]
	output_routing: proc "c" (plugin: ^clap_plugin_t, element_id: clap_id, event_type: u16) -> u32,

	// Exchanges main-thread events, as process() does audio-thread ones: the inputs
	// routed ROUTE_MAIN_THREAD, with header.time 0, in in; outputs (PIXELS, RUMBLE,
	// TEXT) into out. Called when there are inputs to deliver, and after
	// request_process_main_thread(), when in may be empty. Never called from inside a
	// call the plugin is making. A valid host only puts this extension's events in in,
	// but a plugin checks header.space_id and header.type, carefully and fully as in
	// process(), and skips what it does not know; see checking spaces at the top.
	// [main-thread]
	process_main_thread: proc "c" (plugin: ^clap_plugin_t, _in: ^clap_input_events_t, out: ^clap_output_events_t),

	// Devices or panels came or went; re-read the lists. The ids of devices, panels and
	// elements which are still there are unchanged. Held state is cleared by the RESET
	// for each panel, not by this call.
	// [main-thread]
	hardware_changed: proc "c" (plugin: ^clap_plugin_t),

	// A GRAPHIC display: the API the plugin would rather draw it with. Assign one of the
	// CLAP_EMBEDDED_HARDWARE_DISPLAY_API_ strings, or a string of the plugin's
	// that lives as long as the plugin, and return true; false for no preference. The
	// host need not honour it; the config says which API it offers.
	// [main-thread]
	display_get_preferred_api: proc "c" (plugin: ^clap_plugin_t, display_id: clap_id, api: ^cstring) -> bool,

	// The host offers a GRAPHIC display, to be drawn with config->api, once it has asked
	// input_routing; true claims it, false leaves it to the host and to TEXT events, or
	// refuses that API, and the host may offer another. Allocate drawing resources here.
	// [main-thread]
	display_open: proc "c" (plugin: ^clap_plugin_t, display_id: clap_id, config: ^clap_embedded_hardware_display_config_t) -> bool,

	// Shown or hidden, e.g. under a system menu or on suspend. Hidden is a good time to
	// stop animating.
	// [main-thread]
	display_set_visible: proc "c" (plugin: ^clap_plugin_t, display_id: clap_id, visible: bool),

	// Draws one frame into frame->surface, as frame->api says: for pixels/2 into
	// frame->surface.pixels->data, listing what changed in its damage. Only called while
	// visible, and only for an API which renders on request. Returns a
	// clap_embedded_hardware_render_result.
	// [main-thread]
	display_render: proc "c" (plugin: ^clap_plugin_t, display_id: clap_id, frame: ^clap_embedded_hardware_frame_t) -> u32,

	// The host takes a claimed display back, e.g. when its panel goes, on suspend or
	// before destroy; free what display_open allocated.
	// [main-thread]
	display_close: proc "c" (plugin: ^clap_plugin_t, display_id: clap_id),

	// The host's device goes to sleep or wakes; see -- Lifecycle -- at the top.
	// [main-thread]
	suspend: proc "c" (plugin: ^clap_plugin_t),
	resume:  proc "c" (plugin: ^clap_plugin_t),
}

clap_plugin_embedded_hardware_t :: clap_plugin_embedded_hardware

