class_name Constants

enum Units {
	GOLEM = 0,
	SKELETON = 1,
	DUMMY = 67,
}

const UNIT_SCENES: Dictionary[Units, String] = {
	Units.GOLEM: "uid://dxkpb5e8exjie",
	Units.SKELETON: "uid://b62kqsf27g1j6",
	Units.DUMMY: "uid://bvcwdfkqunnpr",
}

const UNIT_BUTTON_TEXTURES: Dictionary[Units, String] = {
	Units.GOLEM: "uid://yx77racjwd62",
	Units.SKELETON: "uid://bbqowjhbe8bn6",
	Units.DUMMY: "",
}

const UNIT_COSTS: Dictionary[Units, int] = {
	Units.GOLEM: 25,
	Units.SKELETON: 1,
	Units.DUMMY: 67,
}

const ROCK_COSTS: Dictionary[int, int] = {
	0: 20,
	1: 30,
	2: 40,
	4: 60,
}
