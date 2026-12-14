class_name GameTypes


enum Suspects {
		Grandma,
		Fatale,
		Businessman,
		Goon,
		Squatter,
		Super,
		Ollie,
		None
	}

enum SuspectState {
	Undiscovered,
	Known,
	Cleared
}

const SUSPECT_NAMES : Dictionary[Suspects, String] = {
	Suspects.Grandma: "Grandma Lollipop",
	Suspects.Fatale: "Veronica",
	Suspects.Businessman: "Gage",
	Suspects.Goon: "The Goon",
	Suspects.Squatter: "The Squatter",
	Suspects.Super: "The Superintendent",
	Suspects.Ollie: "Ollie Lollipop"	
}

enum Items {
		NoItem,
		Button,
		BulletShell,
		Coat,
		Envelope,
		SquatterHat,
		ExWifePhoto,
		Cigarette,
		Alcohol,
		Toy
	}
