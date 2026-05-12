;*************************************
; Shoot Em Out v1.10
; Purebasic v6.30 / Canvas2D v1.00
; 12-05-2026 by Peace^TST / Testaware
;*************************************

EnableExplicit

#VER$	=	"1.10"

; Zoom-Factor
CompilerIf	Defined(C2D_Z, #PB_Constant)	=	0
	#C2D_Z	=	2.0
CompilerEndIf

IncludePath	"..\Canvas2D\Include\"	; adapt path of include

DeclareModule	IsC2D

	XIncludeFile	"C2D_Types.pbi"

	#IsC2D_Music	=	#XMU_TPT

	#IsC2D_Clear		=	0
	#IsC2D_GdiPlus		=	1
	#IsC2D_Bitmap		=	1
	#IsC2D_BitmapColor=	1
	#IsC2D_Buffer		=	1
	#IsC2D_Anim			=	1
	#IsC2D_Pixel3D		=	1
	#IsC2D_Font			=	1
	#IsC2D_Text			=	1
	#IsC2D_MoveText	=	1
	#IsC2D_Copper		=	1
	#IsC2D_FontColor	=	1
	#IsC2D_Splatter	=	1

	;#IsC2D_File	=	1
	;#IsC2D_Help	=	1

	XIncludeFile	"C2D_Defaults.pbi"

EndDeclareModule

XIncludeFile	"C2D_Module.pbi"
;***************************************************

#C2D_G	=	0	; #Gadget
#C2D_W	=	320	*	#C2D_Z	; Zoomed width
#C2D_H	=	224	*	#C2D_Z	; Zoomed height

#IsSFX	=	1	; soundfx on?

CompilerIf	#IsSFX
	InitSound()
CompilerEndIf
Enumeration	; Sfx
	#SFX_MENU
	#SFX_TURN
	#SFX_SHOT
	#SFX_HIT
	#SFX_READY
	#SFX_QUALY
	#SFX_BLOOD
	#SFX_WALK
	#SFX_YIPPEE
EndEnumeration

Enumeration	; Bitmap Images
	#I_LOGO
	#I_RED
	#I_YELLOW
	#I_GREEN
	#I_GREY
	#I_DOOR_L
	#I_DOOR_R
	#I_BLOOD
EndEnumeration
Enumeration	; Animation
	#A_SHOT		; Fireshot
	#A_BLOOD		; Explode bonuses
EndEnumeration
Enumeration	; TargetMode
	#M_TURN_ON
	#M_TURN_OFF
EndEnumeration
Enumeration	; GameScreen
	#GS_MENU
	#GS_READY
	#GS_PLAY
	#GS_FAME
	#GS_ABOUT
	#GS_EXIT
	#GS_INPUT
	#GS_OVER
EndEnumeration
Enumeration	; Font
	#F_MAIN
	#F_BIG	; Shot Out
	#F_SPTS	; Points 1,3,10
	#F_SBNS	; +Bonus
	#F_SBAD	; -10
EndEnumeration
Enumeration	; Text
	#T_START
	#T_COPY	; Copyright
	#T_BACK	; Back
	#T_OVER	; Game Over
	#T_NAME	; Enter your name
	#T_MENU	; Mainmenu
	#T_MODE	; Gamemode
	#T_MUSIC	; Music on/of
	#T_HITS	; Statistic
	#T_10
	#T_03
	#T_01
	#T_BAD	; -10
	#T_B5		; +5  Lemming
	#T_B15	; +15 Zombie
	#T_B20	; +20 & Bonus when 2..5 bullseye
	#T_B25	; +25 Bee
	#T_B30	; +30
	#T_B40	; +40
	#T_B50	; +50 & Rat
	#T_BULL	; +100 hit golden bullseye (exact center)
EndEnumeration

Enumeration	; LemmingCaseAnim
	#L_TOP_DOWN
	#L_TOP_CLOSE
	#L_TOP_WALK
	#L_TOP_JUMP
	#L_BOTTOM_DOWN
	#L_BOTTOM_CLOSE
	#L_BOTTOM_WALK
EndEnumeration

#Y_LEM_TOP	=	16		*	#C2D_Z
#Y_LEM_BOT	=	160	*	#C2D_Z	; final landing pos for ambrella

#RND_ANIMAL	=	7	; rnd <= n activate of rat, bee, zombie, lemming
						; the smaller the number, the higher the probability

#MAX_BEE		=	12	; max bees 12
#MAX_RAT		=	4	; max rats 4
#MAX_ZOM		=	2	; max zombies 2
#MAX_LEM		=	10	; max lemmings 10

#F_W	=	7	*	#C2D_Z
#F_H	=	8	*	#C2D_Z
#F_Y	=	14	*	#C2D_Z

#Y_BOTTOM		=	#C2D_H - (#F_H + 6 * #C2D_Z)	; Copyright / Back
#Y_MENU			=	76	*	#C2D_Z

#Y_DOORFRAME	=	93	*	#C2D_Z	; in game doorfront

#MAX_MODE		=	4		; max. gamemodes 0-4 = 5!
#MAX_TOP			=	19		; entries per highscore
#MAX_ALPHA		=	512	; startalpha for points

#BUDY_COLUMN	=	5	; targets per each column
#MAX_TARGETS	=	5	; displayed targets (1-5)
#ZOMBIE_SCALE	=	0.6	*	#C2D_Z

#SPLATTER_BLOOD	=	5
#SPLATTER_STAR		=	#SPLATTER_BLOOD	+	1

#ID_INI0	=	C2D::ID_MAGIC('S','E','O',0)	; ID for ini ('S'hoot'E'm'O'ut'0')

Structure	RS_Init
	GameMode.i		; 0, 1, 2, 3
	GameName$[#MAX_MODE+1]
	GamePoints.i	; 500, 1000, 3000, 5000
	GameScreen.b	; menu, play, info...
	GameDelay.i		; Time delay to start
	Wait.q
	Sleep.q			; slow down gamescreen Time + 16
	IsPlayMusic.i
	IsMusicOn.b
	IsSfx.i
	IsMouse.i		; shot?
	IsMainMenu.i	; always back to menu
	IsPts.i			; blinking points active?
	m_x.i
	m_y.i
	HitTargets.i	; number of current targets to hit
	TotalTargets.i	; number of total targets per game
	Rest.i
	TotalScore.f
	HitEye.i		; bullseye (exact in center)
	HitScore.i
	HitBonus.i
	HitCenter.i
	Hit10.i
	Hit3.i
	Hit1.i
	HitMissed.i
	HitRat.i
	HitBee.i
	HitZom.i
	HitLem.i
	IsStatistic.i
	IsShotAnim.i
	IsCountAnim.i
	SplatterID.i
	IsSplatter.i
	IsBloodA.i
	IsBloodW.i
	IsBloodH.i
	IsBonus.i	; bonuspoints
	IsBonusA.i
	IsBonusX.f
	IsBonusY.f
	GoldenShot.i	; star image
	VKey.i
	FileName$
	*MusicStart
	*MusicEnd
EndStructure
Global	RS_Init.RS_Init

Structure	RS_Target
	IsOn.i
	Mode.i
	IsTime.i
	Wait.i
	x.f	; centerX
	y.f	; centerY
	w.i
	h.i
	x_pos.i	; mousehitposX
	y_pos.i	; mousehitposY
	x_bull.i	; pixelexactCenterX
	y_bull.i	; pixelexactCenterY
	t_p.i		; textid
	t_a.i		; alpha
	t_x.f
	t_y.f
EndStructure
Global	NewList	RS_Target.RS_Target()

Structure	RS_Animal
	IsOn.i
	State.i	; lemming-state down/open/close/walk
	ID.i		; maindraw anim idl/idr
	IDL.i		; left anim
	IDR.i		; right anim
	Time.q
	x_speed.f
	y_speed.f
	x_max.f
	y_max.f
	x.f
	y.f
	w.f
	h.f
EndStructure
Global	NewList	RS_Rat.RS_Animal()
Global	NewList	RS_Bee.RS_Animal()
Global	NewList	RS_Zom.RS_Animal()
Global	NewList	RS_LemWalk.RS_Animal()
Global	NewList	RS_LemOpen.RS_Animal()
Global	NewList	RS_LemClose.RS_Animal()
Global	NewList	RS_LemDown.RS_Animal()

Structure	RS_Top
	Name$
	Score.f
	Blink.i
EndStructure
Global	Dim	Top.RS_Top(#MAX_MODE, #MAX_TOP)

Macro	mInclude(NAME)
	CompilerIf	IsC2D::#IsC2D_File
		Data.s	NAME
	CompilerElse
		IncludeBinary	NAME
	CompilerEndIf
EndMacro
Macro	mBitmap(ID, A, B)
 	CompilerIf	IsC2D::#IsC2D_File
 		C2D::BitmapInit(ID, A)
 	CompilerElse
		C2D::BitmapInit(ID, A, B)
	CompilerEndIf
EndMacro
Macro	mSound(ID, A)
	CompilerIf	#IsSFX
		CompilerIf	IsC2D::#IsC2D_File
			LoadSound(ID, PeekS(A))
		CompilerElse
			CatchSound(ID, A)
		CompilerEndIf
	CompilerEndIf
EndMacro

Macro	mPlaySFX(ID, VOLUME=40)
	CompilerIf	#IsSFX
		PlaySound(ID, 0, VOLUME)
	CompilerEndIf
EndMacro

Macro	mC2D_Copyright()
	C2D::TextDraw(#T_COPY, 0, #Y_BOTTOM)
EndMacro
Macro	mC2D_Back()
	C2D::TextDraw(#T_BACK, 0, #Y_BOTTOM, C2D_Blink())
EndMacro
Macro	mC2D_Logo()
	C2D::BitmapDraw(#I_LOGO, 0, 8 * #C2D_Z, 255, C2D::#C2F_CenterX)
EndMacro

Macro	mSplatterBlood(X, Y)
	RS_Init\SplatterID	+	1
	If	RS_Init\SplatterID	>	#SPLATTER_BLOOD
		RS_Init\SplatterID	=	0
	EndIf
	C2D::SplatterAcceleration(RS_Init\SplatterID, Random(300,100), Random(300,100))
	C2D::SplatterGravity(RS_Init\SplatterID, Random(180))
	RS_Init\IsSplatter	=	C2D::SplatterStart(RS_Init\SplatterID, X, Y)
EndMacro

Procedure	C2D_MusicPlay()
	CompilerIf	IsC2D::#IsC2D_Music
		If	RS_Init\IsPlayMusic	=	#False	And	RS_Init\IsMusicOn
			RS_Init\IsPlayMusic	=	#True
			C2D::TextInit(#T_MUSIC, @"MUSIC OFF", C2D::#C2F_CenterX)
			C2D::MusicPlay(RS_Init\MusicStart, RS_Init\MusicEnd)
		EndIf
	CompilerElse
		C2D::TextInit(#T_MUSIC, @"NO MUSIC", C2D::#C2F_CenterX)
	CompilerEndIf
EndProcedure
Procedure	C2D_MusicStop()
	CompilerIf	IsC2D::#IsC2D_Music
		If	RS_Init\IsPlayMusic	And	RS_Init\IsMusicOn	=	0
			RS_Init\IsPlayMusic	=	#False
			C2D::TextInit(#T_MUSIC, @"MUSIC ON", C2D::#C2F_CenterX)
			C2D::MusicFree()
		EndIf
	CompilerEndIf
EndProcedure

Procedure	C2D_Blink()

	Static	a.l = 96, b = 6, Time

	If	C2D::C2D\Time	>	Time

		If	a	>	249	Or	a	<	96
			b	*	-1
		EndIf

		a	+	b

		Time	=	C2D::C2D\Time	+	8

	EndIf

	ProcedureReturn	a

EndProcedure
Procedure	C2D_Shot()

	With	RS_Init

		\m_x	=	WindowMouseX(0)
		\m_y	=	WindowMouseY(0)

		If	\m_x	>=	0	And	\m_y	>=	0

			\IsMouse	=	#True

			If	\GameScreen	=	#GS_PLAY
				\IsShotAnim	=	C2D::AnimPlayStart(#A_SHOT)
				mPlaySFX(#SFX_SHOT)
			EndIf

		Else

			\IsMouse		=	#False

		EndIf

		ProcedureReturn	\IsMouse

	EndWith

EndProcedure
Procedure	C2D_Points()
	With	RS_Init
		C2D::TextStringDraw(0.176 * #C2D_W, 4 * #C2D_Z, Str(Int(\TotalScore)))	; round down
		C2D::TextStringDraw(0.510 * #C2D_W, 4 * #C2D_Z, Str(\Rest))
		C2D::TextStringDraw(0.900 * #C2D_W, 4 * #C2D_Z, Str(\HitScore))
	EndWith
EndProcedure
Procedure	C2D_Statistic()

	Protected	t$, p.f

	With	RS_Init

		If	\IsStatistic	:	ProcedureReturn	:	EndIf

		\IsStatistic	=	#True	; reset in menu start

		p	=	\Hit10	+	\Hit3	+	\Hit1	+	\HitMissed
		p	=	((1.0	/	\TotalTargets)	*	(\Hit10	+	\Hit3	+	\Hit1))	/	p

		p	=	(p * 1.00 * (\Hit10 - \HitMissed))	+	(p * 0.30 * \Hit3)	+	(p * 0.10 * \Hit1)	+
		 	 	(p * 1.00 * \HitEye)	+	; extrapoints
		 	 	(p * 0.50 * \HitBee)	+
		 	 	(p * 0.25 * \HitRat)	+
		 	 	(p * 0.15 * \HitZom)	+
		 	 	(p * 0.05 * \HitLem)

		p	*	100	; percent

		\TotalScore	+	p	:	If	\TotalScore	<	#Null	:	\TotalScore	=	#Null	:	EndIf

		t$	=	 "FINAL POINTS:"+	StrF(\TotalScore, 2)	+	"||"	+
		  	 	 LSet("GOLDEN EYE",	12, ".")	+	":"	+	RSet(Str(\HitEye),	4)	+	" *100|" +
		  	 	 LSet("BULLS EYE",	12, ".")	+	":"	+	RSet(Str(\Hit10),		4)	+	" * 10|" +
		  	 	 LSet("THREE",			12, ".")	+	":"	+	RSet(Str(\Hit3),		4)	+	" *  3|"	+
		  	 	 LSet("ONE",			12, ".")	+	":"	+	RSet(Str(\Hit1),		4)	+	" *  1|" +
		  	 	 LSet("LEMMINGS",		12, ".")	+	":"	+	RSet(Str(\HitLem),	4)	+	" *  5|"	+
		  	 	 LSet("ZOMBIES",		12, ".")	+	":"	+	RSet(Str(\HitZom),	4)	+	" * 15|"	+
		  	 	 LSet("RATS",			12, ".")	+	":"	+	RSet(Str(\HitRat),	4)	+	" * 25|"	+
		  	 	 LSet("BEES",			12, ".")	+	":"	+	RSet(Str(\HitBee),	4)	+	" * 50|" +
		  	 	 LSet("MISSED",		12, ".")	+	":"	+	RSet(Str(\HitMissed),4)	+	" *-10||"+
		  	 	 "SHOOTING ACCURACY:"	+	RTrim(RTrim(StrF(p, 2), "0"), ".")	+	"%"	; percent
	EndWith

	C2D::FontGap(#F_MAIN, -#C2D_Z / 2, #C2D_Z / 2)
	C2D::TextInit(#T_HITS, @t$, C2D::#C2F_CenterX)
	C2D::FontGap(#F_MAIN, -#C2D_Z / 2, 6 * #C2D_Z)

EndProcedure
Procedure	C2D_Targets()	; Switch targets (bees, rats, zombies...) on!

	Protected	i

	RS_Init\HitTargets=	#Null
	RS_Init\HitScore	=	#Null
	RS_Init\HitCenter	=	#Null
	RS_Init\IsMouse	=	#Null

	; reste state of display targets
	ForEach	RS_Target()
		RS_Target()\IsOn	=	#Null
	Next

	; not more targets than in max. gamemode (1=min, 5=max)
	Repeat
		i	=	Random(#MAX_TARGETS, 1)
	Until	RS_Init\Rest	-	i	*	10	>=	#Null

	; activate random targets
	While	i
		i	-	1
		SelectElement(RS_Target(), Random(ListSize(RS_Target()) - 1))
		If	RS_Target()\IsOn	=	#Null
			RS_Init\HitTargets	+	1
		EndIf
		RS_Target()\IsOn	=	1
	Wend

	ForEach	RS_Target()
		If	RS_Target()\IsOn
			RS_Target()\Mode	=	#M_TURN_ON
			RS_Target()\Wait	=	C2D::C2D\Time	+	Random(900, 700)	*	RS_Init\HitTargets	;+	Random(1000); set here time until turn out each
			If	ListIndex(RS_Target())	<	#BUDY_COLUMN	; max. 5 per column
				C2D::Pixel3DAngle(ListIndex(RS_Target()), 0, -512, 0)
			Else
				C2D::Pixel3DAngle(ListIndex(RS_Target()), -512, 0, 0)
			EndIf
		EndIf
	Next

	; this is the main-checker until finish
	With	RS_Init
		\TotalTargets	+	\HitTargets
		\Rest				-	\HitTargets	*	10
		\HitBonus		=	\HitTargets	; all shots in bullseye
		\Wait				=	C2D::MA_Time()	+	800	*	\HitTargets	+	Random(5555, 1000)	; wait until turn all targets on
	EndWith

	; *******************************************************
	; *** ANIMALS *******************************************
	; *******************************************************
	If	RS_Init\Rest	>	#Null

		;*************************
		;- *** RAT jumping l/r ***
		;*************************
		If	Random(#RND_ANIMAL)	<=	2
			ForEach	RS_Rat()
				With	RS_Rat()
					If	\IsOn	=	#Null	And	Random(1)
						\IsOn		=	#True
						If	Random(1)
							\ID	=	\IDR
						Else
							\ID	=	\IDL
						EndIf
						C2D::AnimFrame(\ID, Random(C2D::AnimCount(\ID)-1))
						\w	=	C2D::AnimW(\ID)
						\h	=	C2D::AnimH(\ID)
						\y	=	184	*	#C2D_Z	-	Random(2 * \h, \h)
						\x_speed	=	Random(26, 18)	*	#C2D_Z	*	0.11
						\y_speed	=	Random(7)	*	#C2D_Z
						If	\ID	=	\IDR
							\x	=	-\w
						Else
							\x_speed	*	-1
							\x	=	#C2D_W
						EndIf
						\Time	=	C2D::MA_Time()	+	Random(3333)
					EndIf
				EndWith
			Next
		EndIf

		;*************************
		;- *** BEE summing l/r ***
		;*************************
		If	Random(#RND_ANIMAL)	<=	1
			ForEach	RS_Bee()
				With	RS_Bee()
					If	\IsOn	=	#Null	And	Random(1)
						\IsOn	=	#True
						If	Random(1)
							\ID	=	\IDR
						Else
							\ID	=	\IDL
						EndIf
						C2D::AnimFrame(\ID, Random(C2D::AnimCount(\ID)-1))
						\w	=	C2D::AnimW(\ID)
						\h	=	C2D::AnimH(\ID)
						\y	=	#Y_DOORFRAME	+	C2D::BitmapH(#I_DOOR_L)	*	(0.27	+	Random(20) * 0.01); starty-pos of bee
						\x_speed	=	Random(16, 12)	*	#C2D_Z	*	0.1
						\y_speed	=	Random(84)	*	0.0001
						\x_max	=	5	; max turn fly-direction (temp)
						If	\ID	=	\IDR
							\x	=	-\w
						Else
							\x_speed	*	-1
							\x	=	#C2D_W
						EndIf
						\Time	=	C2D::MA_Time()	+	Random(3333)
					EndIf
				EndWith
			Next
		EndIf

		;****************************
		;- *** ZOMBIE walking l/r ***
		;****************************
		If	Random(#RND_ANIMAL)	<=	1
			ForEach	RS_Zom()
				With	RS_Zom()
					If	\IsOn	=	#Null	And	Random(1)
						\IsOn	=	#True
						If	Random(1)
							\ID	=	\IDR
						Else
							\ID	=	\IDL
						EndIf
						C2D::AnimFrame(\ID, Random(C2D::AnimCount(\ID)-1))
						\w	=	C2D::AnimW(\ID)
						\h	=	C2D::AnimH(\ID)
						\y	=	0.80 * #C2D_H - \h
						\x_speed	=	0.46	*	#C2D_Z
						If	\ID	=	\IDR
							\x	=	-\w
						Else
							\x_speed	*	-1
							\x	=	#C2D_W
						EndIf
						\Time	=	C2D::MA_Time()	+	Random(3333)
					EndIf
				EndWith
			Next
		EndIf

		;***************************************
		;- *** LEMMING ambrella/marching l/r ***
		;***************************************
		If	Random(#RND_ANIMAL)	<=	2
			ForEach	RS_LemWalk()
				If	RS_LemWalk()\IsOn	=	#Null	And	Random(1)

					i	=	ListIndex(RS_LemWalk())
					SelectElement(RS_LemClose(),i)
					SelectElement(RS_LemDown(), i)
					SelectElement(RS_LemOpen(), i)

					; *** LEMMING ***
					With	RS_LemWalk()

						\IsOn		=	#True
						\State	=	#L_TOP_DOWN	; fall from top

						\x			=	#C2D_W	/	2	+	C2D::MA_RMP(#C2D_W / 5)
						\y_speed	=	(0.158	+	0.007	*	Random(15))	*	#C2D_Z

						; *** LEMMING marching l/r when ambrella is landed ***
						If	\x	<	#C2D_W	/	2
							i	=	0	:	\x_speed	=	-0.16	*	#C2D_Z
						Else
							i	=	1	:	\x_speed	=	0.16	*	#C2D_Z
						EndIf

						If	i
							\ID	=	\IDR
						Else
							\ID	=	\IDL
						EndIf

						\w	=	C2D::AnimW(\ID)
						\h	=	C2D::AnimH(\ID)

						; down l/r
						If	i
							RS_LemDown()\ID	=	RS_LemDown()\IDR
						Else
							RS_LemDown()\ID	=	RS_LemDown()\IDL
						EndIf
						RS_LemDown()\w	=	C2D::AnimW(RS_LemDown()\ID)
						RS_LemDown()\h	=	C2D::AnimH(RS_LemDown()\ID)

						; ambrella open l/r
						If	i
							RS_LemOpen()\ID	=	RS_LemOpen()\IDR
						Else
							RS_LemOpen()\ID	=	RS_LemOpen()\IDL
						EndIf
						RS_LemOpen()\w	=	C2D::AnimW(RS_LemOpen()\ID)
						RS_LemOpen()\h	=	C2D::AnimH(RS_LemOpen()\ID)

						; ambrella close l/r
						If	i
							RS_LemClose()\ID	=	RS_LemClose()\IDR
						Else
							RS_LemClose()\ID	=	RS_LemClose()\IDL
						EndIf
						RS_LemClose()\w=	C2D::AnimW(RS_LemClose()\ID)
						RS_LemClose()\h=	C2D::AnimH(RS_LemClose()\ID)

						\y		=	-RS_LemDown()\h
						\Time	=	C2D::MA_Time()	+	Random(3333)

					EndWith

				EndIf
			Next
		EndIf

	EndIf

	mPlaySFX(#SFX_TURN)

EndProcedure

Procedure	C2D_Load()

	Protected	a, b, t$

	With	RS_Init

		\FileName$	=	ProgramFilename()
		\FileName$	=	GetPathPart(\FileName$)	+	GetFilePart(\FileName$, #PB_FileSystem_NoExtension)	+	".ini"

		If	ReadFile(0,	\FileName$, #PB_Ascii)

			If	ReadLong(0)	=	#ID_INI0

				For	a	=	0	To	#MAX_MODE
					For	b	=	0	To	#MAX_TOP
						Top(a, b)\Name$	=	ReadString(0)
						Top(a, b)\Score	=	ReadFloat(0)
						Top(a, b)\Blink	=	0
					Next
				Next

				\GameMode	=	ReadByte(0)
				\IsMusicOn	=	ReadByte(0)

			EndIf

			CloseFile(0)

		EndIf

		; ----------------------------
		; if error! set all to default
		; ----------------------------
		If	a	=	0
			For	a	=	0	To	#MAX_MODE
				For	b	=	0	To	#MAX_TOP
					Top(a, b)\Name$	=	PeekS(?t_tst)
					Top(a, b)\Score	=	((#MAX_TOP	+	1)	*	10	-	b	*	10)	*	(a	+	1)	*	0.25
					Top(a, b)\Blink	=	0
				Next
			Next
			\GameMode	=	0
			\IsMusicOn	=	1
		EndIf

		t$	=	"GAMEMODE:"	+	\GameName$[\GameMode]
		C2D::TextInit(#T_MODE, @t$, C2D::#C2F_CenterX)

		\GameScreen	=	#GS_MENU

	EndWith

EndProcedure
Procedure	C2D_Save()

	Protected	a, b

	With	RS_Init
		If	Len(\FileName$)	And	CreateFile(0, \FileName$, #PB_Ascii)

			WriteLong(0, #ID_INI0)	; ID SEO0

			For	a	=	0	To	#MAX_MODE
				For	b	=	0	To	#MAX_TOP
					WriteStringN(0,Top(a, b)\Name$)
					WriteFloat(0, 	Top(a, b)\Score)
				Next
			Next

			WriteByte(0, \GameMode)
			WriteByte(0, \IsMusicOn)

			CloseFile(0)

		EndIf
	EndWith

EndProcedure

Procedure	C2D_About()

	Static	sfx

	If	C2D::C2D\Time	>	RS_Init\Sleep

		Protected	y.f	=	WindowMouseY(0)

		If	y	<	0
			y	=	0
		Else
			y	-	17	*	#C2D_Z
			y	=	(#C2D_H * 0.5  - y) * 0.025 * #C2D_Z
		EndIf

		C2D::BufferClear()

		mC2D_Logo()

		C2D::MoveTextSpeed(0, y)
		C2D::MoveTextDraw(0)

		C2D::CopperDraw(0, 68 * #C2D_Z)
		C2D::CopperDraw(1, #C2D_H - 56 * #C2D_Z)

		mC2D_Back()	; blinking "BACK"

		With	RS_Init

			\m_y	=	WindowMouseY(0)

			If	\m_y	>=	#Y_BOTTOM	And	\m_y	<=	#Y_BOTTOM + #F_H

				StretchBlt_(C2D::C2D\hDC, #NUL, #Y_BOTTOM - #F_H / 2, #C2D_W, 2 * #F_H, C2D::C2D\hDC, #NUL, #Y_BOTTOM, #C2D_W, #F_H, #SRCCOPY)

				If	sfx	=	#False	:	mPlaySFX(#SFX_MENU, 10)	:	sfx	=	#True	:	EndIf

				If	\IsMouse
					\IsMouse		=	#False
					\GameScreen	=	#GS_MENU
				EndIf

			ElseIf	\IsMouse

				\IsMouse		=	#False

			Else

				sfx	=	#False

			EndIf

			\Sleep	=	C2D::C2D\Time	+	16

		EndWith

	EndIf

EndProcedure
Procedure	C2D_Fame()

	Static	sfx
	Protected	i, y = 8 * #C2D_Z, t$

	With	RS_Init
		If	C2D::C2D\Time	>	\Sleep

			C2D::BufferClear()

			C2D::TextDraw(#T_MODE, 0, y)

			y	+	6	*	#C2D_Z

			For	i	=	0	To	#MAX_TOP

				y	+	#F_H + #C2D_Z

				t$	=	RSet(Str(i + 1), 2, " ") + ". " + LSet(Top(\GameMode, i)\Name$, 10, ".")	+ RSet(StrF(Top(\GameMode, i)\Score,2), 10, ".")

				C2D::TextStringDraw((#C2D_W - Len(t$) * (#F_W + 1)) * 0.5, y, t$)

				If	Top(\GameMode, i)\Blink
					C2D::BufferSinX(60 * #C2D_Z, y, #C2D_W - 120 * #C2D_Z, #F_H, 2 * #C2D_Z, 24.0 * #C2D_Z, 12.0 * #C2D_Z)
				EndIf

			Next

			mC2D_Back()

			\m_y	=	WindowMouseY(0)

			If	\m_y	>=	#Y_BOTTOM	And	\m_y	<=	#Y_BOTTOM + #F_H

				StretchBlt_(C2D::C2D\hDC, #NUL, #Y_BOTTOM - #F_H / 2, #C2D_W, 2 * #F_H, C2D::C2D\hDC, #NUL, #Y_BOTTOM, #C2D_W, #F_H, #SRCCOPY)

				If	sfx	=	#False	:	mPlaySFX(#SFX_MENU, 10)	:	sfx	=	#True	:	EndIf

				If	\IsMouse

					; back to mainmenu?

					\IsMouse		=	#False
					\GameScreen	=	#GS_MENU

				EndIf

			ElseIf	\IsMouse

				\IsMouse	=	#False

			ElseIf	\VKey	=	#VK_F1	;	reset highscore-list!

				\VKey	=	#Null

				For	i	=	0	To	#MAX_TOP
					Top(\GameMode, i)\Score	=	((#MAX_TOP	+	1)	*	10	-	i	*	10)	*	(\GameMode	+	1)	*	0.25
					Top(\GameMode, i)\Name$	=	PeekS(?t_tst)
				Next

			Else

				sfx	=	#False

			EndIf

			\Sleep	=	C2D::C2D\Time	+	16

		EndIf
	EndWith

EndProcedure
Procedure	C2D_Input()

	Static	t$, Time
	Protected	a, b

	If	C2D::C2D\Time	>	RS_Init\Sleep

		C2D_MusicPlay()

		C2D::BufferClear()

		Select	RS_Init\VKey

			Case	#VK_A	To	#VK_Z, #VK_SPACE

				If	Len(t$)	<	10
					t$	+	Chr(65 + RS_Init\VKey	-	#VK_A)
				EndIf

			Case	#VK_BACK

				If	Len(t$)
					t$	=	Left(t$, Len(t$) - 1)
				EndIf

			Case	#VK_RETURN

				RS_Init\GameScreen	=	#GS_FAME	; show highscore

				If	t$
					With	RS_Init	; sort highscores

						t$	=	Trim(t$)

						Top(\GameMode, #MAX_TOP)\Name$	=	t$
						Top(\GameMode, #MAX_TOP)\Score	=	\TotalScore

						For	a	=	0	To	#MAX_TOP
							For	b	=	0	To	#MAX_TOP
								If	Top(\GameMode, a)\Score	>	Top(\GameMode, b)\Score
									Swap	Top(\GameMode, a)\Name$, Top(\GameMode, b)\Name$
									Swap	Top(\GameMode, a)\Score, Top(\GameMode, b)\Score
								EndIf
							Next
						Next

						For	a	=	0	To	#MAX_TOP
							If	Top(\GameMode, a)\Score	=	\TotalScore	And	Top(\GameMode, a)\Name$	=	t$
								Top(\GameMode, a)\Blink	=	#True
							Else
								Top(\GameMode, a)\Blink	=	#False
							EndIf
						Next

					EndWith
				EndIf

		EndSelect

		RS_Init\VKey	=	#Null	; important!
		RS_Init\Sleep	=	C2D::C2D\Time	+	150

		mC2D_Logo()
		mC2D_Copyright()

		C2D::TextDraw(#T_NAME, 0, 92 * #C2D_Z)

		a	=	Len(t$)

		; input$
		If	a
			C2D::TextStringDraw((#C2D_W - a * #F_W) * 0.5, 112 * #C2D_Z, t$)
		EndIf

		; blinking cursor
		Time	+	1
		If	Time	>	2
			Time	=	0
 		Else
 			C2D::TextStringDraw((#C2D_W - a * #F_W) * 0.5 + a * (#F_W - 1) + a * 2, 112 * #C2D_Z, "_")
		EndIf

	EndIf

EndProcedure
Procedure	C2D_GameOver()

	With	RS_Init
		If	C2D::C2D\Time	>	\Sleep

			C2D::BufferBackDraw()

			C2D_Points()

			C2D::BitmapDraw(#I_RED, 304 * #C2D_Z, 39 * #C2D_Z)	; traffic off

			C2D::TextDraw(#T_OVER, #C2D_Z, 0.19 * #C2D_H, C2D_Blink())
			C2D::TextDraw(#T_HITS, 0, 0.29 * #C2D_H)

			If	\IsMouse

				\IsMouse	=	#Null

				If	\IsMainMenu
					\GameScreen	=	#GS_MENU
				Else
					\GameScreen	=	#GS_PLAY
				EndIf

			EndIf

			\Sleep	=	C2D::C2D\Time	+	16

		EndIf
	EndWith

EndProcedure

Procedure	C2D_Menu()

	Static	t$, i, sfx

	With	RS_Init
		If	C2D::C2D\Time	>	RS_Init\Sleep

			C2D::BufferClear()

			C2D_MusicPlay()
			mC2D_Logo()
			mC2D_Copyright()

			C2D::TextDraw(#T_MENU,	0, #Y_MENU)	; menu
			C2D::TextDraw(#T_START,	0, #Y_MENU, C2D_Blink())	; start
			C2D::TextDraw(#T_MODE,	0, #Y_MENU + 1 * #F_Y)		; gamemode
			C2D::TextDraw(#T_MUSIC,	0, #Y_MENU + 4 * #F_Y)		; music

			;\m_x	=	WindowMouseX(0)
			\m_y	=	WindowMouseY(0)

			If	\m_y	>=	#Y_MENU And \m_y <= #Y_MENU + #F_H
				i	=	0
			ElseIf	\m_y	>=	#Y_MENU + 1 * #F_Y	And \m_y <= #Y_MENU + 1 * #F_Y + #F_H
				i	=	1
			ElseIf	\m_y	>=	#Y_MENU + 2 * #F_Y	And \m_y <= #Y_MENU + 2 * #F_Y + #F_H
				i	=	2
			ElseIf	\m_y	>=	#Y_MENU + 3 * #F_Y	And \m_y <= #Y_MENU + 3 * #F_Y + #F_H
				i	=	3
			ElseIf	\m_y	>=	#Y_MENU + 4 * #F_Y	And \m_y <= #Y_MENU + 4 * #F_Y + #F_H
				i	=	4
			ElseIf	\m_y	>=	#Y_MENU + 5 * #F_Y	And \m_y <= #Y_MENU + 5 * #F_Y + #F_H
				i	=	5
			ElseIf	\m_y	>=	#Y_MENU + 6 * #F_Y	And \m_y <= #Y_MENU + 6 * #F_Y + #F_H
				i	=	6
			Else
				\IsMouse	=	#False	; avoid wrong click by move!
				i	=	-1
			EndIf

			If	i	>=	0	And	i	<>	sfx	:	mPlaySFX(#SFX_MENU, 10)	:	EndIf	:	sfx	=	i

			If	i	>=	0

				StretchBlt_(C2D::C2D\hDC, #NUL, #Y_MENU + i * #F_Y - #F_H / 2, #C2D_W, 2 * #F_H, C2D::C2D\hDC, #NUL, #Y_MENU + i * #F_Y, #C2D_W, 1 * #F_H, #SRCCOPY)
				;StretchBlt_(C2D::C2D\hDC, #NUL, #Y_MENU + i * #F_Y - #F_H / 2, #C2D_W, 2 * #F_H, C2D::C2D\hDC, (#C2D_W - C2D::TextW(#T_MENU)) * 0.5, #Y_MENU + i * #F_Y, C2D::TextW(#T_MENU), 1 * #F_H, #SRCCOPY)
				;StretchBlt_(C2D::C2D\hDC, #NUL, #Y_MENU + i * #F_Y, #C2D_W, 1 * #F_H, C2D::C2D\hDC, (#C2D_W - C2D::TextW(#T_MENU)) * 0.5, #Y_MENU + i * #F_Y, C2D::TextW(#T_MENU), 1 * #F_H, #SRCCOPY)

				If	\IsMouse

					\IsMouse	=	#False

					Select	i

						Case	0	; *** START NEW GAME ***
							\GameScreen	=	#GS_READY	; -> #GS_PLAY

							Select	\GameMode
								Case	0	:	\GamePoints	=	100
								Case	1	:	\GamePoints	=	500
								Case	2	:	\GamePoints	=	1000
								Case	3	:	\GamePoints	=	3000
								Case	4	:	\GamePoints	=	5000
							EndSelect

							\Rest				=	\GamePoints
							\TotalScore		=	#Null
							\TotalTargets	=	#Null
							\HitEye			=	#Null
							\HitScore		=	#Null
							\HitMissed		=	#Null
							\Hit1				=	#Null
							\Hit3				=	#Null
							\Hit10			=	#Null
							\HitRat			=	#Null
							\HitBee			=	#Null
							\HitZom			=	#Null
							\HitLem			=	#Null
							\IsBonusA		=	#Null
							\Wait				=	#Null
							\IsPts			=	#Null
							\IsSfx			=	#Null
							\VKey				=	#Null
							\IsCountAnim	=	#Null
							\IsSplatter		=	#Null
							\IsShotAnim		=	#Null
							\IsBloodA		=	#Null
							\IsMainMenu		=	#Null	; must!
							\IsStatistic	=	#Null	; must!

							; all animals off
							ForEach	RS_Bee()	:	RS_Bee()\IsOn	=	#False	:	Next
							ForEach	RS_Rat()	:	RS_Rat()\IsOn	=	#False	:	Next
							ForEach	RS_Zom()	:	RS_Zom()\IsOn	=	#False	:	Next
							ForEach	RS_LemWalk()	:	RS_LemWalk()\IsOn	=	#False	:	Next
							ForEach	RS_Target()		:	RS_Target()\t_a	=	#Null		:	Next

							CompilerIf	IsC2D::#IsC2D_Music
								; C2D_MusicStop() won't work correctly, so must do manually
								RS_Init\IsPlayMusic	=	#False
								C2D::MusicFree()
							CompilerEndIf

							\GameDelay		=	C2D::MA_Time()	+	3600

						Case	1	; *** GAMEMODE ***
							\GameMode	+	1	:	If	\GameMode	>	#MAX_MODE	:	\GameMode	=	0	:	EndIf

							t$	=	"GAMEMODE:"	+	\GameName$[\GameMode]
							C2D::TextInit(#T_MODE, @t$, C2D::#C2F_CenterX)

						Case	2	; *** STATISTIC ***
							\IsMainMenu	=	#True	; must! to go back to this menu
							\Rest			=	#Null
							\TotalScore	=	#Null
							\HitScore	=	#Null
							\GameScreen	=	#GS_OVER

						Case	3	; *** HIGHSCORE ***
							\GameScreen	=	#GS_FAME

						Case	4	; *** MUSIC ON/OFF ***
							RS_Init\IsMusicOn	!	1

							If	RS_Init\IsMusicOn
								C2D_MusicPlay()
							Else
								C2D_MusicStop()
							EndIf

						Case	5	; *** ABOUT ***
							\GameScreen	=	#GS_ABOUT

						Case	6	; *** EXIT ***
							\GameScreen	=	#GS_EXIT

					EndSelect

				EndIf
			EndIf

			\Sleep	=	C2D::C2D\Time	+	16

		EndIf
	EndWith

EndProcedure

Procedure	C2D_Ready()

	; switch traffic light - time delay before start

	C2D::BufferBackDraw()

	C2D_Points()	; draw shooted points

	With	RS_Init

		If	\GameDelay	>	C2D::C2D\Time

			Select	(\GameDelay	-	C2D::C2D\Time)	/	1800
				Case	1
					C2D::BitmapDraw(#I_RED,		304 * #C2D_Z, 39 * #C2D_Z)

					CompilerIf	#IsSFX
						If	RS_Init\IsSfx	<>	1	:	mPlaySFX(#SFX_QUALY)	:	RS_Init\IsSfx	=	1	:	EndIf
					CompilerEndIf

				Case	0
					C2D::BitmapDraw(#I_YELLOW,	304 * #C2D_Z, 56 * #C2D_Z)
					CompilerIf	#IsSFX
						If	RS_Init\IsSfx	<>	0	:	mPlaySFX(#SFX_READY, 80)	:	RS_Init\IsSfx	=	0	:	EndIf
					CompilerEndIf

			EndSelect

			If	\IsShotAnim
				\IsShotAnim	=	C2D::AnimPlayDraw(#A_SHOT, \m_x - 4 * #C2D_Z, \m_y - 4 * #C2D_Z)
			EndIf

			ProcedureReturn

		EndIf

		\GameScreen	=	#GS_PLAY	; *** now start playing ***

	EndWith

EndProcedure
Procedure	C2D_Play()

	Static	IsOver, t$

	Protected	i, IsOn, IsTarget, ax.f, ay.f, Color.l

	C2D::BufferBackDraw()

	C2D_Points()	; draw shooted points

	;{ *** turning the targets *** }
	ForEach	RS_Target()

		i	=	ListIndex(RS_Target())

		If	RS_Target()\IsOn	And	C2D::Pixel3DDraw(i, RS_Target()\x, RS_Target()\y)

			IsTarget	=	#True	; set traffic-light to green

			If	i	<	#BUDY_COLUMN
				ay	=	C2D::RS_Pixel3D()\RS_Pixel()\ay
			Else
				ax	=	C2D::RS_Pixel3D()\RS_Pixel()\ax
			EndIf

			Select	RS_Target()\Mode

				Case	#M_TURN_ON

					If	i	<	#BUDY_COLUMN
						If	ay	<	0
							RS_Init\HitScore	=	#False
							C2D::Pixel3DRotate(i, 0, 20, 0)
						ElseIf	ay	<>	0
							C2D::Pixel3DAngle(i, 0, 0, 0)
						EndIf
					Else
						If	ax	<	0
							RS_Init\HitScore	=	#False
							C2D::Pixel3DRotate(i, 20, 0, 0)
						ElseIf	ax	<>	0
							C2D::Pixel3DAngle(i, 0, 0, 0)
						EndIf
					EndIf

					If	C2D::C2D\Time	>=	RS_Target()\Wait	; Time out? Turn out!
						RS_Target()\Mode	=	#M_TURN_OFF
					Else
						IsOn	=	#True
					EndIf

				Case	#M_TURN_OFF

					If	i	<	#BUDY_COLUMN
						If	ay	>	-512
							IsOn	=	#True
							C2D::Pixel3DRotate(i, 0, -20, 0)
						ElseIf	ay	<>	0
							RS_Target()\IsOn	=	#False
						EndIf
					Else
						If	ax	>	-512
							IsOn	=	#True
							C2D::Pixel3DRotate(i, -20, 0, 0)
						ElseIf	ax	<>	0
							RS_Target()\IsOn	=	#False
						EndIf
					EndIf

			EndSelect

		EndIf
	Next
	;}

	With	RS_Init

		;{ *** shot with mouse or ctrl? *** }
		If	IsOn	And	\IsMouse

			Color	=	Point(\m_x, \m_y)

			Select	Color
				Case	#Yellow, #Red, #Blue, $EE2200, $00AA00
					ForEach	RS_Target()

						; target hit by shot?

						If	RS_Target()\IsOn				And
						  	RS_Target()\t_a	<=	#Null	And
						  	\m_x	>=	RS_Target()\x_pos	And
						  	\m_y	>=	RS_Target()\y_pos	And
						  	\m_x	<=	RS_Target()\w		And
						  	\m_y	<=	RS_Target()\h

							RS_Target()\Mode	=	#M_TURN_OFF

							If	\m_y	<=	#C2D_H	*	0.265	; toptargets?
								Select	Color
									Case	#Red		:	Color	=	#Yellow
									Case	$EE2200	:	Color	=	#Red
									Case	$00AA00	:	Color	=	#Blue
								EndSelect
							EndIf

							Select	Color
								Case	#Yellow
									\TotalScore	+	10
									\HitScore	+	10
									\Hit10		+	1
									\HitCenter	+	1
									RS_Target()\t_p	=	#T_10
								Case	#Red
									\TotalScore	+	3
									\HitScore	+	3
									\Hit3			+	1
									RS_Target()\t_p	=	#T_03
								Case	#Blue
									\TotalScore	+	1
									\HitScore	+	1
									\Hit1			+	1
									RS_Target()\t_p	=	#T_01
								Default
									Color	=	#Null
							EndSelect

							If	Color	; *** bonus ? ***

								; min. 2 targets and all hits in bullseye (10 pts)? then add bonus +targets * 10!
								If	\HitBonus	>=	2	And	\HitCenter	=	\HitBonus

									\HitBonus	*	10
									\HitScore	+	\HitBonus
									\TotalScore	+	\HitBonus

									Select	\HitBonus
										Case	20	:	RS_Target()\t_p	=	#T_B20
										Case	30	:	RS_Target()\t_p	=	#T_B30
										Case	40	:	RS_Target()\t_p	=	#T_B40
										Case	50	:	RS_Target()\t_p	=	#T_B50
									EndSelect

								EndIf

								; *********************************************************
								; *** GOLDEN SHOT *** hit exact bullseye? = +100 pts (star)
								; *********************************************************
								;\m_x	=	RS_Target()\x_bull	:	\m_y	=	RS_Target()\y_bull
								If	\m_x	=	RS_Target()\x_bull	And	\m_y	=	RS_Target()\y_bull
									\HitEye		+	1
									\HitScore	+	100
									\TotalScore	+	100
									RS_Target()\t_p	=	#T_BULL	; +100
									\IsSplatter	=	C2D::SplatterStart(#SPLATTER_STAR, \m_x, \m_y)
								EndIf

								\IsPts	=	#True	; flag show points

								RS_Target()\t_a	=	#MAX_ALPHA
								RS_Target()\t_x	=	\m_x	-	C2D::TextW(RS_Target()\t_p)	*	0.5
								RS_Target()\t_y	=	\m_y	-	C2D::TextH(RS_Target()\t_p)	*	0.5

								mPlaySFX(#SFX_HIT, 100)

								\IsMouse	=	#Null	; must to not wrong detect shot missed!

							EndIf

							Break

						EndIf
					Next

			EndSelect

		ElseIf	IsOn	=	#Null	And	C2D::C2D\Time	>=	\Wait

			If	\Rest	<=	#Null	; game over?

				If	\IsCountAnim	=	#Null	And	\IsSplatter	=	#Null

					C2D_Statistic()

					If	IsOver
						IsOver		=	#Null
						\GameScreen	=	#GS_OVER
					ElseIf	\TotalScore	>	Top(\GameMode, #MAX_TOP)\Score	; new score?
						\VKey			=	#Null
						\GameScreen	=	#GS_INPUT	; enter new highscore
					Else
						\GameScreen	=	#GS_MENU		; back to mainmenu
					EndIf

				EndIf

			ElseIf	IsOver	=	#Null	; go on with new targets

				C2D_Targets()

			EndIf

		ElseIf	IsOn			=	#Null	And
		      	\Rest			<=	#Null	And
		      	IsOver		=	#Null	And
		      	IsTarget		=	#Null	And
		      	\IsPts		=	#Null	And
		      	\IsCountAnim=	#Null	And
		      	\IsBloodA	=	#Null	And
		      	\IsBonusA	=	#Null	And
		      	\IsSplatter	=	#Null	; game over!

			IsOver	=	#True

			C2D_Statistic()

			\Wait	=	C2D::C2D\Time	+	2000	; wait to finish anim / turn of targets

		EndIf
		;}

 		;{ *** traffic-light red, yellow & green *** }
		If	IsTarget
			C2D::BitmapDraw(#I_GREEN,	304 * #C2D_Z, 73 * #C2D_Z)
		Else
			If	\Rest	>	#Null	And	C2D::C2D\Time	>=	\Wait	-	750
				C2D::BitmapDraw(#I_YELLOW,	304 * #C2D_Z, 56 * #C2D_Z)
			Else
				C2D::BitmapDraw(#I_RED,	304 * #C2D_Z, 39 * #C2D_Z)
			EndIf
		EndIf
		;}

		\IsCountAnim	=	#Null	; reset also for door-frame

		;{ *** rat running left / right and hit? *** }
		ForEach	RS_Rat()
			If	RS_Rat()\IsOn	And	C2D::C2D\Time	>	RS_Rat()\Time

				RS_Rat()\x	+	RS_Rat()\x_speed

				C2D::AnimDraw(RS_Rat()\ID, RS_Rat()\x, RS_Rat()\y + Sin(C2D::C2D\Time * 0.0034 ) * RS_Rat()\y_speed)

				RS_Rat()\IsOn	=	C2D::AnimSeen(RS_Rat()\ID)

				If	\IsMouse	And	C2D::AnimZone(RS_Rat()\ID, \m_x, \m_y)	; rat hit by shot?

					\IsMouse	=	#Null	; must to not detect shot missed!

					mPlaySFX(#SFX_BLOOD)

					RS_Rat()\IsOn	=	#Null

					\HitRat		+	1

					\TotalScore	+	25
					\HitScore	+	25

					\IsBonus		=	#T_B25	; "+25"
					\IsBonusX	=	\m_x	-	C2D::TextW(\IsBonus)	*	0.5
					\IsBonusY	=	\m_y	-	C2D::TextH(\IsBonus)	*	0.5
					\IsBonusA	=	#MAX_ALPHA

					\IsBloodA	=	C2D::AnimPlayStart(#A_BLOOD)

					mSplatterBlood(RS_Init\m_x, RS_Init\m_y)

				EndIf

				\IsCountAnim	+	1

			EndIf
		Next
		;}
		;{ *** bee flying left / right and hit? *** }
		ForEach	RS_Bee()
			If	RS_Bee()\IsOn	And	C2D::C2D\Time	>	RS_Bee()\Time

				RS_Bee()\x	+	RS_Bee()\x_speed

				C2D::AnimDraw(RS_Bee()\ID, RS_Bee()\x, RS_Bee()\y + Sin((C2D::C2D\Time + Random(84)) * RS_Bee()\y_speed ) * 12 * #C2D_Z)

				RS_Bee()\IsOn	=	C2D::AnimSeen(RS_Bee()\ID)

				If	\IsMouse	And	C2D::AnimZone(RS_Bee()\ID, \m_x, \m_y)	; bee hit by shot?

					\IsMouse	=	#Null	; must to not detect shot missed!

					mPlaySFX(#SFX_BLOOD)

					RS_Bee()\IsOn	=	#Null

					\HitBee		+	1

					\TotalScore	+	50
					\HitScore	+	50

					\IsBonus		=	#T_B50	; "+50"
					\IsBonusX	=	\m_x	-	C2D::TextW(\IsBonus)	*	0.5
					\IsBonusY	=	\m_y	-	C2D::TextH(\IsBonus)	*	0.5
					\IsBonusA	=	#MAX_ALPHA

					\IsBloodA	=	C2D::AnimPlayStart(#A_BLOOD)

					mSplatterBlood(RS_Init\m_x, RS_Init\m_y)	; Bloody particles

				ElseIf	RS_Bee()\x_max	>=	#Null	; swap fly-direction?

					If	Random(100)	<=	1
						If	(RS_Bee()\x_speed	>	#Null	And	RS_Bee()\x	>	#C2D_W	*	0.60)	Or
						  	(RS_Bee()\x_speed	<	#Null	And	RS_Bee()\x	<	#C2D_W	*	0.40)

							RS_Bee()\x_max	-	1
							RS_Bee()\x_speed	*	-1

							If	RS_Bee()\ID	=	RS_Bee()\IDR
								RS_Bee()\ID	=	RS_Bee()\IDL
							Else
								RS_Bee()\ID	=	RS_Bee()\IDR
							EndIf

						EndIf
					EndIf
				EndIf

				\IsCountAnim	+	1

			EndIf
		Next
		;}

		;{ *** lemming ambrella/marching l/r and hit? *** }
		ForEach	RS_LemWalk()
			If	RS_LemWalk()\IsOn	And	C2D::C2D\Time	>	RS_LemWalk()\Time

				i	=	ListIndex(RS_LemWalk())
				SelectElement(RS_LemDown(), i)
				SelectElement(RS_LemOpen(), i)
				SelectElement(RS_LemClose(),i)

				Select	RS_LemWalk()\State

					Case	#L_TOP_DOWN	;	fall from top of canvas

						i	=	RS_LemDown()\ID

						RS_LemWalk()\y	+	RS_LemWalk()\y_speed

						C2D::AnimDraw(i, RS_LemWalk()\x + Sin(C2D::C2D\Time * 0.0064) * 8 * #C2D_Z, RS_LemWalk()\y)

						If	RS_LemWalk()\y	>=	#Y_LEM_TOP	; landed on top-targets?

							RS_LemWalk()\x	=	C2D::AnimX(i)
							RS_LemWalk()\y	=	#Y_LEM_TOP
							C2D::AnimPlayStart(RS_LemClose()\ID)

							RS_LemWalk()\State	=	#L_TOP_CLOSE

						EndIf

					Case	#L_TOP_CLOSE	; close ambrella on top

						i	=	RS_LemClose()\ID

						If	C2D::AnimPlayDraw(i, RS_LemWalk()\x, RS_LemWalk()\y)	=	#Null

							RS_LemWalk()\x	=	C2D::AnimX(i)
							RS_LemWalk()\y	=	#Y_LEM_TOP	+	6	*	#C2D_Z

							If	RS_LemWalk()\x_speed	<	0
								RS_LemWalk()\x_max	=	RS_LemWalk()\x	-	0.18	*	#C2D_W	; left pos to jump down
							Else
								RS_LemWalk()\x_max	=	RS_LemWalk()\x	+	0.18	*	#C2D_W	; right pos to jump down
							EndIf

							RS_LemWalk()\State	=	#L_TOP_WALK

						EndIf

					Case	#L_TOP_WALK	; walk on top

						i	=	RS_LemWalk()\ID

						RS_LemWalk()\x	+	RS_LemWalk()\x_speed

						C2D::AnimDraw(i, RS_LemWalk()\x, RS_LemWalk()\y)

						If	(RS_LemWalk()\x_speed	<	0	And	RS_LemWalk()\x	<	RS_LemWalk()\x_max)	Or
						  	(RS_LemWalk()\x_speed	>	0	And	RS_LemWalk()\x	>	RS_LemWalk()\x_max)

							mPlaySFX(#SFX_YIPPEE)	; jump down from top

							RS_LemWalk()\x	=	C2D::AnimX(i)
							RS_LemWalk()\y	=	C2D::AnimY(i)
							C2D::AnimPlayStart(RS_LemOpen()\ID)	; open ambrella

							RS_LemWalk()\State	=	#L_TOP_JUMP

						EndIf


					Case	#L_TOP_JUMP	; jump from top & open ambrella

						i	=	RS_LemOpen()\ID

						RS_LemWalk()\y	+	RS_LemWalk()\y_speed	*	(3.2 + (Random(7) * Random(1))) * #C2D_Z

						If	RS_LemWalk()\y	>=	#Y_LEM_BOT	; crashed on bottom floor?

							RS_LemWalk()\IsOn	=	#Null

							mPlaySFX(#SFX_BLOOD)

							mSplatterBlood(RS_LemWalk()\x + RS_LemWalk()\w * 0.5, #Y_LEM_BOT + RS_LemOpen()\h * 0.75)	; crashed on floor!

						Else

							If	C2D::AnimPlayDraw(i, RS_LemWalk()\x, RS_LemWalk()\y)	=	#Null
								RS_LemWalk()\State	=	#L_BOTTOM_DOWN
							EndIf

						EndIf

					Case	#L_BOTTOM_DOWN	; fall to bottom floor

						i	=	RS_LemDown()\ID

						RS_LemWalk()\y	+	RS_LemWalk()\y_speed

						C2D::AnimDraw(i, RS_LemWalk()\x + Sin(C2D::C2D\Time * 0.0064) * 8 * #C2D_Z, RS_LemWalk()\y)

						If	RS_LemWalk()\y	>=	#Y_LEM_BOT

							RS_LemWalk()\x =	C2D::AnimX(i)	; real x-pos (sin)
							RS_LemWalk()\y =	#Y_LEM_BOT
							C2D::AnimPlayStart(RS_LemClose()\ID)

							RS_LemWalk()\State	=	#L_BOTTOM_CLOSE

						EndIf

					Case	#L_BOTTOM_CLOSE	; close ambrella on bottom

						i	=	RS_LemClose()\ID

						If	C2D::AnimPlayDraw(i, RS_LemWalk()\x, RS_LemWalk()\y)	=	#Null

							RS_LemWalk()\x	=	C2D::AnimX(i)
							RS_LemWalk()\y	=	#Y_LEM_BOT	+	6	*	#C2D_Z

							RS_LemWalk()\State	=	#L_BOTTOM_WALK

						EndIf

					Default	; Case	#L_BOTTOM_WALK	; walk on bottom floor to l/r out

						i	=	RS_LemWalk()\ID	; must! for shot-range

						RS_LemWalk()\x	+	RS_LemWalk()\x_speed

						C2D::AnimDraw(i, RS_LemWalk()\x, RS_LemWalk()\y)

						RS_LemWalk()\IsOn	=	C2D::AnimSeen(i)

				EndSelect

				If	\IsMouse	And	C2D::AnimZone(i, \m_x, \m_y)	; lemming hits by shot?

					\IsMouse	=	#Null	; must to not detect shot missed!

					mPlaySFX(#SFX_BLOOD)

					RS_LemWalk()\IsOn	=	#Null

					\HitLem		+	1

					\TotalScore	+	5
					\HitScore	+	5

					\IsBonus		=	#T_B5	; "+5"
					\IsBonusX	=	\m_x	-	C2D::TextW(\IsBonus)	*	0.5
					\IsBonusY	=	\m_y	-	C2D::TextH(\IsBonus)	*	0.5
					\IsBonusA	=	#MAX_ALPHA

					\IsBloodA	=	C2D::AnimPlayStart(#A_BLOOD)

					mSplatterBlood(RS_Init\m_x, RS_Init\m_y)

				EndIf

				\IsCountAnim	+	1	; Lemming & Blood

			EndIf
		Next
		;}

		;{ *** zombie walking left / right and hit? *** }
		ForEach	RS_Zom()
			If	RS_Zom()\IsOn	And	C2D::C2D\Time	>	RS_Zom()\Time

				RS_Zom()\x	+	RS_Zom()\x_speed

				i	=	C2D::AnimDraw(RS_Zom()\ID, RS_Zom()\x, RS_Zom()\y)

				RS_Zom()\IsOn	=	C2D::AnimSeen(RS_Zom()\ID)

				If	\IsMouse	And
				  	\m_x	>=	RS_Zom()\x	And	\m_x	<=	RS_Zom()\x	+	RS_Zom()\w	And
				  	\m_y	>=	RS_Zom()\y	And	\m_y	<=	RS_Zom()\y	+	21	*	#ZOMBIE_SCALE	; headshot?

					Color	=	Point(\m_x, \m_y)

					If	(Color&#Blue)>>16 > Color&#Red Or (Color&#Green)>>8 > Color&#Red	; headshot only (it's a bad zombie)

						\IsMouse	=	#Null	; must to not wrong detect shot missed!

						mPlaySFX(#SFX_BLOOD)

						RS_Zom()\IsOn	=	#Null

						\HitZom		+	1

						\TotalScore	+	15
						\HitScore	+	15

						\IsBonus		=	#T_B15	; "+15"
						\IsBonusX	=	\m_x	-	C2D::TextW(\IsBonus)	*	0.5
						\IsBonusY	=	\m_y	-	C2D::TextH(\IsBonus)	*	0.5
						\IsBonusA	=	#MAX_ALPHA

						\IsBloodA	=	C2D::AnimPlayStart(#A_BLOOD)

						mSplatterBlood(\m_x, \m_y)

					EndIf

					CompilerIf	#IsSFX
					Else
						If	i	=	0	Or	i	=	6	:	mPlaySFX(#SFX_WALK, 8)	:	EndIf
					CompilerEndIf

				EndIf

				\IsCountAnim	+	1

			EndIf
		Next
		;}

		; shot missed = -10 pts?
		If	\IsMouse

			\IsMouse		=	#Null	; always off

			\TotalScore	-	10
			\HitScore	-	10
			\HitMissed	+	1	; missed shot

			\IsBonus		=	#T_BAD	; "-10"
			\IsBonusX	=	\m_x	-	C2D::TextW(\IsBonus)	*	0.5
			\IsBonusY	=	\m_y	-	C2D::TextH(\IsBonus)	*	0.5
			\IsBonusA	=	#MAX_ALPHA

		EndIf

		;{ *** Points move up & blend by alpha *** }
		If	\IsPts
			\IsPts	=	#Null
			ForEach	RS_Target()
				If	RS_Target()\t_a	; alpha?
					\IsPts	=	#True
					i	=	RS_Target()\t_a	:	If	i	>	255	:	i	=	255	:	EndIf
					C2D::TextDraw(RS_Target()\t_p, RS_Target()\t_x + Sin(RS_Target()\t_a * 0.013) * 3 * #C2D_Z, RS_Target()\t_y, i)
					RS_Target()\t_y	-	0.32	*	#C2D_Z
					RS_Target()\t_a	-	8	:	If	RS_Target()\t_a	<	#Null	:	RS_Target()\t_a	=	#Null	:	EndIf
				EndIf
			Next
		EndIf

		; shot missed?
		If	\IsBonusA	>	#Null
			i	=	\IsBonusA	:	If	i	>	255	:	i	=	255	:	EndIf
			C2D::TextDraw(\IsBonus, \IsBonusX + Cos(\IsBonusA * 0.013) * 3 * #C2D_Z, \IsBonusY, i)
			\IsBonusY	-	0.32	*	#C2D_Z
			\IsBonusA	-	8	:	If	\IsBonusA	<	#Null	:	\IsBonusA	=	#Null	:	EndIf
		EndIf
		;}

		; bee/rat/lemming/zombie blood-xplode?
		If	\IsBloodA
			\IsBloodA	=	C2D::AnimPlayDraw(#A_BLOOD, \m_x - \IsBloodW * 0.5, \m_y - \IsBloodH * 0.5)
		EndIf

		If	\IsSplatter
			\IsSplatter	=	0
			For	i	=	0	To	#SPLATTER_STAR
				\IsSplatter	+	C2D::SplatterDraw(i, (188 - i) * #C2D_Z)
			Next
		EndIf

		; doorframe l/r?
		If	\IsCountAnim
			C2D::BitmapDraw(#I_DOOR_L, -7 * #C2D_Z,				#Y_DOORFRAME)
			C2D::BitmapDraw(#I_DOOR_R, #C2D_W - 17 * #C2D_Z,	#Y_DOORFRAME)
		EndIf

		; shot-anim?
		If	\IsShotAnim
			\IsShotAnim	=	C2D::AnimPlayDraw(#A_SHOT, \m_x - 4 * #C2D_Z, \m_y - 4 * #C2D_Z)
		EndIf

	EndWith

EndProcedure
Procedure	C2D_Init()

	Protected	i, t$

	OpenWindow(0, 0, 0, #C2D_W, #C2D_H, MA_C2DOS("Shoot Em Out v" + #VER$), #PB_Window_SystemMenu|#PB_Window_ScreenCentered)
	StickyWindow(0, #True)
	CompilerIf	IsC2D::#IsC2D_File
		SetClassLongPtr_(WindowID(0), #GCL_HCURSOR, LoadCursorFromFile_("gfx\Cursor.cur"))
	CompilerElse
		SetClassLongPtr_(WindowID(0), #GCL_HCURSOR, LoadCursor_(GetModuleHandle_(#Null), 8001))
	CompilerEndIf

	CanvasGadget(#C2D_G, 0, 0, #C2D_W, #C2D_H)
	DisableGadget(#C2D_G, 1)

	C2D::Init(#C2D_G, 12)

	CompilerIf	#C2D_Z	<	2	; for fontscales only!
		C2D::Quality(#PB_Image_Smooth)
	CompilerElse
		C2D::Quality(#PB_Image_Raw)
	CompilerEndIf

	; ********************************************************
	;{ *** FONTS / TEXTS / BONUS-POINTS

	; fonts
	mBitmap(0, ?i_font0, ?e_font0)
	C2D::FontInit(  #F_MAIN, C2D::BitmapImage(0))	; mainfont
	C2D::FontColor( #F_MAIN, $20C0E0, "#0123456789")
	C2D::FontBorder(#F_MAIN)
	C2D::FontScale( #F_MAIN, #C2D_Z * 0.5)
	C2D::FontGap(   #F_MAIN, -#C2D_Z / 2, 6 * #C2D_Z)
	C2D::FontShadow(#F_MAIN, #C2D_Z, #C2D_Z, 160)

	; bigfont "SHOT OUT"
	C2D::FontInit(		#F_BIG, C2D::BitmapImage(0))
	C2D::FontBorder(	#F_BIG)
	C2D::FontScale(	#F_BIG, #C2D_Z)
	C2D::FontColor(	#F_BIG, #Red)
	C2D::FontShadow(	#F_BIG, #C2D_Z, #C2D_Z, 160)

	mBitmap(0, ?i_font1, ?e_font1)
	C2D::FontInit(#F_SPTS, C2D::BitmapImage(0))	:	C2D::FontScale(#F_SPTS, #C2D_Z)	:	C2D::FontBorder(#F_SPTS)	; small font points!
	C2D::FontInit(#F_SBNS, C2D::BitmapImage(0))	:	C2D::FontScale(#F_SBNS, #C2D_Z)	:	C2D::FontColor(#F_SBNS, $30DF00)	:	C2D::FontBorder(#F_SBNS)	; small font bonus!
	C2D::FontInit(#F_SBAD, C2D::BitmapImage(0))	:	C2D::FontScale(#F_SBAD, #C2D_Z)	:	C2D::FontColor(#F_SBAD, $0808FF)	:	C2D::FontBorder(#F_SBAD)	; small font bad!

	CompilerIf	#C2D_Z	<	2
		C2D::Quality(#PB_Image_Raw)
	CompilerEndIf

	; numbers
	C2D::FontSelect(#F_SPTS)
	C2D::TextInit(#T_10,	@"10")
	C2D::TextInit(#T_03,	@"3")
	C2D::TextInit(#T_01,	@"1")

	C2D::FontSelect(#F_SBNS)
	C2D::TextInit(#T_B5,		@"+5")	; lemming
	C2D::TextInit(#T_B15,	@"+15")	; zombie
	C2D::TextInit(#T_B20,	@"+20")
	C2D::TextInit(#T_B25,	@"+25")	; bee
	C2D::TextInit(#T_B30,	@"+30")
	C2D::TextInit(#T_B40,	@"+40")
	C2D::TextInit(#T_B50,	@"+50")	; also rat
	C2D::TextInit(#T_BULL,	@"+100")	; +100 points for pixelexact bullseye

	C2D::FontSelect(#F_SBAD):	C2D::TextInit(#T_BAD,	@"-10")	; missed
	C2D::FontSelect(#F_BIG)	:	C2D::TextInit(#T_OVER,	@"SHOOT#OUT", C2D::#C2F_CenterX)	; game over / shot out

	C2D::FontSelect(#F_MAIN)	; maintexts
	t$	=	FormatDate("SHOOT EM OUT BY TESTAWARE %yyyy FREEWARE", #PB_Compiler_Date)
	C2D::TextInit(#T_COPY,	@t$, C2D::#C2F_CenterX)
	C2D::TextInit(#T_NAME,	@"ENTER YOUR NAME", C2D::#C2F_CenterX)
	C2D::TextInit(#T_BACK,	@"BACK", C2D::#C2F_CenterX)
	C2D::TextInit(#T_MENU,	@"||STATISTIC|HALL OF FAME||ABOUT|EXIT", C2D::#C2F_CenterX)
	C2D::TextInit(#T_START,	@"START", C2D::#C2F_CenterX)
	C2D::TextInit(#T_MUSIC, @"MUSIC ON", C2D::#C2F_CenterX)
	C2D::TextInit(#T_HITS,	@"|NO STATISTIC|COMPLETE A SHOOTOUT FIRST", C2D::#C2F_CenterX)

	SelectElement(C2D::RS_FontMap()\Char(), 3)
	RS_Init\GoldenShot	=	C2D::RS_FontMap()\Char()\i	; BonusStarImage for golden shot (exact center)
	;}
	; ********************************************************

	; ******************************************************************************************************************
	;{ back-buffered shooting hall
	; ******************************************************************************************************************
	mBitmap(0, ?i_back, ?e_back)	:	C2D::BitmapScale(0, #C2D_Z)
	mBitmap(#I_DOOR_L, ?i_door, ?e_door)	:	C2D::BitmapScale(#I_DOOR_L, #C2D_Z)
	mBitmap(#I_DOOR_R, ?i_door, ?e_door)	:	C2D::BitmapScale(#I_DOOR_R, #C2D_Z)	:	C2D::BitmapFlip(#I_DOOR_R)

	StartDrawing(CanvasOutput(#C2D_G))
	C2D::BitmapDraw(0, 0, 0)
	C2D::BitmapDraw(#I_DOOR_L, -7 * #C2D_Z, #Y_DOORFRAME)
	C2D::BitmapDraw(#I_DOOR_R, 10 * #C2D_Z + #C2D_W - C2D::BitmapW(#I_DOOR_R), #Y_DOORFRAME)
	C2D::TextStringDraw(5 * #C2D_Z,		4 * #C2D_Z, "POINTS:")
	C2D::TextStringDraw(0.395 * #C2D_W,	4 * #C2D_Z, "REST:")
	C2D::TextStringDraw(0.810 * #C2D_W,	4 * #C2D_Z, "HIT:")
	mC2D_Copyright()
	C2D::BufferBackGrab()
	C2D::BufferClear()
	StopDrawing()

	mBitmap(#I_DOOR_L,	?i_frame, ?e_frame)	:	C2D::BitmapScale(#I_DOOR_L, #C2D_Z)
	mBitmap(#I_DOOR_R,	?i_frame, ?e_frame)	:	C2D::BitmapScale(#I_DOOR_R, #C2D_Z)	:	C2D::BitmapFlip(#I_DOOR_R)
	;}
	; ******************************************************************************************************************

	; ***************************************************************************************
	;{ poly3d targets
	; ***************************************************************************************
	mBitmap(0, ?i_buddy,	?e_buddy)	:	C2D::BitmapScale(0, #C2D_Z)	; target buddy
	mBitmap(1, ?i_target,?e_target)	:	C2D::BitmapScale(1, #C2D_Z)	; target top

	For	i	=	0	To	9	; 5 top / 5 down

		AddElement(RS_Target())

		If	i	<	#BUDY_COLUMN	; Pixel3D center-position
			C2D::Pixel3DInit(i, C2D::BitmapImage(0), -1)		; down buddy target
			RS_Target()\x	=	(i	-	2)	*	(48	*	#C2D_Z)
			RS_Target()\y	=	13	*	#C2D_Z
			RS_Target()\x_bull	=	12	*	#C2D_Z
			RS_Target()\y_bull	=	24	*	#C2D_Z
		Else
			C2D::Pixel3DInit(i, C2D::BitmapImage(1), -1)		; top target
			C2D::Pixel3DAxis(i, 0, C2D::BitmapH(1)	*	0.5)	; move y-axis to turn top/down
			RS_Target()\x	=	(i	-	7)	*	(48	*	#C2D_Z)
			RS_Target()\y	=	-75	*	#C2D_Z
			RS_Target()\x_bull	=	16	*	#C2D_Z
			RS_Target()\y_bull	=	13	*	#C2D_Z	+	C2D::BitmapH(1)	*	0.5
		EndIf

		; mouse x/y & w/h hit position
		RS_Target()\x_pos	=	RS_Target()\x	+	#C2D_W	/	2	-	C2D::Pixel3DW(i)
		RS_Target()\y_pos	=	RS_Target()\y	+	#C2D_H	/	2	-	C2D::Pixel3DH(i)
		RS_Target()\w	=	RS_Target()\x_pos	+	C2D::Pixel3DW(i)	*	2
		RS_Target()\h	=	RS_Target()\y_pos	+	C2D::Pixel3DH(i)	*	2

		RS_Target()\x_bull	+	RS_Target()\x_pos	; centerX if hit, get 25 pts
		RS_Target()\y_bull	+	RS_Target()\y_pos	; centerY

		If	i	>=	#BUDY_COLUMN	:	RS_Target()\h	+	83	*	#C2D_Z	:	EndIf	; top targets

	Next
	;}
	; ***************************************************************************************

	; ********************************************************************
	;{ Animations: Shot, Blod, Rat, Zombie, Lemming & Ambrella, Bee or Bat
	; ********************************************************************
	; anim: shot
	mBitmap(0, ?i_shot, ?e_shot)
	C2D::AnimInit(#A_SHOT,	C2D::BitmapImage(0), 6, 1)	:	C2D::AnimScale(#A_SHOT, 0.8 * #C2D_Z)

	; anim: blood (rat/bee/zombie explode)
	C2D::BitmapShine(0, 1.4)	:	C2D::BitmapShade(0, $2020FF)
	C2D::AnimInit(#A_BLOOD,	C2D::BitmapImage(0), 6, 1)	:	C2D::AnimScale(#A_BLOOD, 1.6 * #C2D_Z)	:	C2D::AnimDelay(#A_BLOOD, 60)
	RS_Init\IsBloodW	=	C2D::AnimW(#A_BLOOD)
	RS_Init\IsBloodH	=	C2D::AnimH(#A_BLOOD)

	C2D::Quality(#PB_Image_Smooth)

	; anim: rat
	mBitmap(0, ?i_rat, ?e_rat)
	While	ListSize(RS_Rat())	<	#MAX_RAT	:	AddElement(RS_Rat())
		With	RS_Rat()
			\IDR	=	C2D::AnimInit(#PB_Any, C2D::BitmapImage(0), 1, 5)	:	C2D::AnimScale(\IDR, 0.25 * #C2D_Z)
			\IDL	=	C2D::AnimCopy(\IDR, #PB_Any, 1)	:	C2D::AnimFlip(\IDL)
		EndWith
	Wend

	C2D::Quality(#PB_Image_Raw)

	; anim: bee
	mBitmap(0, ?i_bee, ?e_bee)	: 	C2D::BitmapLumen(0, 1.2, 1.2, 1.2)
	While	ListSize(RS_Bee())	<	#MAX_BEE	:	AddElement(RS_Bee())
		With	RS_Bee()
			\IDR	=	C2D::AnimInit(#PB_Any, C2D::BitmapImage(0), 4, 1)	:	C2D::AnimScale(\IDR, 0.60 * #C2D_Z)
			\IDL	=	C2D::AnimCopy(\IDR, #PB_Any, 1)	:	C2D::AnimFlip(\IDL)
		EndWith
	Wend

	;C2D::Quality(#PB_Image_Raw)

	; anim: lemming walking
	mBitmap(0, ?i_wlk, ?e_wlk)
	While	ListSize(RS_LemWalk())	<	#MAX_LEM	:	AddElement(RS_LemWalk())
		With	RS_LemWalk()
			\IDR	=	C2D::AnimInit(#PB_Any, C2D::BitmapImage(0), 8, 1)	:	C2D::AnimScale(\IDR, #C2D_Z)	:	C2D::AnimDelay(\IDR, 100)
			\IDL	=	C2D::AnimCopy(\IDR, #PB_Any, 1)	:	C2D::AnimFlip(\IDL)
		EndWith
	Wend

	; anim: ambrella open
	mBitmap(0, ?i_opn, ?e_opn)
	While	ListSize(RS_LemOpen())	<	#MAX_LEM	:	AddElement(RS_LemOpen())
		With	RS_LemOpen()
			\IDR	=	C2D::AnimInit(#PB_Any, C2D::BitmapImage(0), 4, 1)	:	C2D::AnimScale(\IDR, #C2D_Z)	:	C2D::AnimDelay(\IDR, 140)
			\IDL	=	C2D::AnimCopy(\IDR, #PB_Any, 1)	:	C2D::AnimFlip(\IDL)
		EndWith
	Wend

	; anim: ambrella close left/right
	While	ListSize(RS_LemClose())	<	#MAX_LEM	:	AddElement(RS_LemClose())
		With	RS_LemClose()
			\IDR	=	C2D::AnimInit(#PB_Any, C2D::BitmapImage(0), 4, 1)	:	C2D::AnimScale(\IDR, #C2D_Z)	:	C2D::AnimDelay(\IDR, 80)	:	C2D::AnimDirection(\IDR, -1)
			\IDL	=	C2D::AnimCopy(\IDR, #PB_Any, 1)	:	C2D::AnimFlip(\IDL)
		EndWith
	Wend

	; anim: ambrella down lemming
	mBitmap(0, ?i_fal, ?e_fal)
	While	ListSize(RS_LemDown())	<	#MAX_LEM	:	AddElement(RS_LemDown())
		With	RS_LemDown()
			\IDR	=	C2D::AnimInit(#PB_Any, C2D::BitmapImage(0), 4, 1)	:	C2D::AnimScale(\IDR, #C2D_Z)	:	C2D::AnimPingPong(\IDR)	:	C2D::AnimDelay(\IDR, 150)
			\IDL	=	C2D::AnimCopy(\IDR, #PB_Any, 1)	:	C2D::AnimFlip(\IDL)
		EndWith
	Wend

	; anim: zombie
	mBitmap(0, ?i_zom, ?e_zom)
	While	ListSize(RS_Zom())	<	#MAX_ZOM	:	AddElement(RS_Zom())
		With	RS_Zom()
			\IDR	=	C2D::AnimInit(#PB_Any, C2D::BitmapImage(0), 4, 3)	:	C2D::AnimScale(\IDR, #ZOMBIE_SCALE)
			C2D::AnimDelay(\IDR, 125)	:	C2D::AnimDelay(\IDR, 60, 0)	:	C2D::AnimDelay(\IDR, 75, 6)
			\IDL	=	C2D::AnimCopy(\IDR, #PB_Any, 1)	: 	C2D::AnimFlip(\IDL)
		EndWith
	Wend
	;}
	; ********************************************************************

	; logo
	mBitmap(#I_LOGO,	?i_logo,		?e_logo)		:	C2D::BitmapScale(#I_LOGO,	#C2D_Z)

	; traffic-lights
	mBitmap(#I_RED,	?i_red,		?e_red)		:	C2D::BitmapScale(#I_RED,	#C2D_Z)
	mBitmap(#I_YELLOW,?i_yellow,	?e_yellow)	:	C2D::BitmapScale(#I_YELLOW,#C2D_Z)
	mBitmap(#I_GREEN,	?i_green,	?e_green)	:	C2D::BitmapScale(#I_GREEN,	#C2D_Z)
	mBitmap(#I_GREY,	?i_grey,		?e_grey)		:	C2D::BitmapScale(#I_GREY,	#C2D_Z)

	; blood- / bonus-splatter
	For	i	=	0	To	#SPLATTER_BLOOD
		C2D::SplatterInit(i, 3 * #C2D_Z, 64)
		C2D::SplatterSpread(i, 1, 1)
		C2D::SplatterEnergy(i, 800)
		C2D::SplatterGravity(i, 100)
		C2D::SplatterBounce(i, 50)
	Next

	C2D::SplatterInit(#SPLATTER_STAR, 3 * #C2D_Z, 24)
	C2D::SplatterImage(#SPLATTER_STAR, RS_Init\GoldenShot)
	C2D::SplatterEnergy(#SPLATTER_STAR, 800)
	C2D::SplatterSpread(#SPLATTER_STAR, 1, 1)
	C2D::SplatterAcceleration(#SPLATTER_STAR, 100 * #C2D_Z, 100 * #C2D_Z)
	C2D::SplatterGravity(#SPLATTER_STAR, 30)

	; default font gaps (Abstand)!
	C2D::FontGap(#F_MAIN, -#C2D_Z / 2, 2 * #C2D_Z)

	; about
	t$	=	ReplaceString(PeekS(?t_about), "@", FormatDate("%dd.%mm.%yyyy %hh:%ii:%ss", #PB_Compiler_Date))
	C2D::MoveTextInit(0, @t$, 0, 68 * #C2D_Z, #C2D_W, #C2D_H - 100 * #C2D_Z, C2D::#C2F_CenterX)
	;C2D::MoveTextColor(0, $FFFF00FF)

	; copper fade in/out movetext
	C2D::CopperInit(0, 24 * #C2D_Z, ?c_top)
	C2D::CopperInit(1, 24 * #C2D_Z, ?c_down)

	; gamenames of #MAX_MODE
	With	RS_Init
		\GameName$[0]	=	"100"
		\GameName$[1]	=	"500"
		\GameName$[2]	=	"1000"
		\GameName$[3]	=	"3000"
		\GameName$[4]	=	"5000"
	EndWith

	CompilerIf	#IsSFX
		mSound(#SFX_MENU,		?s_hit)		:	SetSoundFrequency(#SFX_MENU, 18000)
		mSound(#SFX_TURN,		?s_turn)
		mSound(#SFX_SHOT,		?s_shot)
		mSound(#SFX_HIT,		?s_hit)
		mSound(#SFX_READY,	?s_ready)
		mSound(#SFX_QUALY,	?s_qualy)
		mSound(#SFX_BLOOD,	?s_blood)
		mSound(#SFX_WALK,		?s_blood)	:	SetSoundFrequency(#SFX_WALK, 15000)
		mSound(#SFX_YIPPEE,	?s_yipe)
	CompilerEndIf

	CompilerIf	IsC2D::#IsC2D_Music
		CompilerIf	IsC2D::#IsC2D_File
			RS_Init\MusicStart	=	C2D::FileLoad(PeekS(?m_music), 1)
			RS_Init\MusicEnd		=	MemorySize(RS_Init\MusicStart)
		CompilerElse
			RS_Init\MusicStart	=	?m_music
			RS_Init\MusicEnd		=	?e_music
		CompilerEndIf
	CompilerEndIf

EndProcedure

C2D_Init()	; main init (gfx/sfx...)
C2D_Load()	; ini

;************************************************
;- *** Mainloop ***
;************************************************
Repeat
	Select	WindowEvent()
		Case	#Null
			If	C2D::Start()
				Select	RS_Init\GameScreen
					Case	#GS_READY	:	C2D_Ready()
					Case	#GS_PLAY		:	C2D_Play()
					Case	#GS_MENU		:	C2D_Menu()
					Case	#GS_INPUT	:	C2D_Input()
					Case	#GS_FAME		:	C2D_Fame()
					Case	#GS_ABOUT	:	C2D_About()
					Case	#GS_OVER		:	C2D_GameOver()
				EndSelect
				C2D::Stop()
			EndIf

		Case	#WM_LBUTTONDOWN	; fire with left mb
			C2D_Shot()

		Case	#WM_KEYDOWN

			RS_Init\VKey	=	EventwParam()

			Select	RS_Init\VKey
				Case	#VK_CONTROL	; fire with ctrl
					C2D_Shot()
				Case	#VK_ESCAPE	; menu or exit without saving
					If	RS_Init\GameScreen	=	#GS_MENU
						Break
					EndIf
					RS_Init\GameScreen	=	#GS_MENU
				Case	#VK_F4
					RS_Init\IsMusicOn	!	1
					If	RS_Init\IsMusicOn
						C2D_MusicPlay()
					Else
						C2D_MusicStop()
					EndIf
				Case	#VK_F5	; pause
					Repeat	:	Until	WaitWindowEvent()	=	#WM_KEYDOWN
			EndSelect

		Case	#PB_Event_CloseWindow
			Break

	EndSelect
Until	RS_Init\GameScreen	=	#GS_EXIT

If	RS_Init\GameScreen	=	#GS_EXIT	; set in menu
	C2D_Save()
EndIf

C2D::Free()

DataSection

	IncludePath	""

	CompilerIf	IsC2D::#IsC2D_Music
		m_music:	:	mInclude("mus\Tommy Gardh - Take Em Out.mod")	:	e_music:
	CompilerEndIf

	CompilerIf	#IsSFX
		s_turn:	:	mInclude("sfx\Turn.wav")
		s_shot:	:	mInclude("sfx\Shot.wav")
		s_hit:	:	mInclude("sfx\Hit.wav")
		s_ready:	:	mInclude("sfx\Ready.wav")
		s_qualy:	:	mInclude("sfx\Qualified.wav")
		s_blood:	:	mInclude("sfx\Blood.wav")
		s_yipe:	:	mInclude("sfx\Yippee.wav")
	CompilerEndIf

	i_logo:		:	mInclude("gfx\ShootEmOut_Logo.png")		:	e_logo:
	i_red:		:	mInclude("gfx\ShootEmOut_Red.png")		:	e_red:
	i_yellow:	:	mInclude("gfx\ShootEmOut_Yellow.png")	:	e_yellow:
	i_grey:		:	mInclude("gfx\ShootEmOut_Grey.png")		:	e_grey:
	i_green:		:	mInclude("gfx\ShootEmOut_Green.png")	:	e_green:

	i_back:		:	mInclude("gfx\ShootEmOut_Back.png")		:	e_back:
	i_door:		:	mInclude("gfx\ShootEmOut_Door.png")		:	e_door:
	i_frame:		:	mInclude("gfx\ShootEmOut_Frame.png")	:	e_frame:
	i_buddy:		:	mInclude("gfx\ShootEmOut_Buddy.png")	:	e_buddy:
	i_target:	:	mInclude("gfx\ShootEmOut_Target.png")	:	e_target:
	i_font0:		:	mInclude("gfx\ShootEmOut_Font0.png")	:	e_font0:
	i_font1:		:	mInclude("gfx\ShootEmOut_Font1.png")	:	e_font1:	; w5xh5

	i_shot:		:	mInclude("gfx\ShootEmOut_Shot.png")		:	e_shot:
	i_rat:		:	mInclude("gfx\ShootEmOut_Rat.png")		:	e_rat:
	i_bee:		:	mInclude("gfx\ShootEmOut_Bee.png")		:	e_bee:
	i_zom:		:	mInclude("gfx\ShootEmOut_Zombie.png")	:	e_zom:
	i_wlk:		:	mInclude("gfx\ShootEmOut_Walk.png")		:	e_wlk:	; lemming walk
	i_fal:		:	mInclude("gfx\ShootEmOut_Fall.png")		:	e_fal:	; lemming fall ambrella
	i_opn:		:	mInclude("gfx\ShootEmOut_Open.png")		:	e_opn:	; lemming open ambrella

	c_top:	:	Data.l	2, $FF000000, $17000000
	c_down:	:	Data.l	2, $17000000, $FF000000

	t_tst:	:	Data.s	"TESTAWARE"

	t_about:
	Data.s	"SHOOT EM OUT V" + #VER$ + "||"	+
	      	"BY||PEACE OF TESTAWARE||||"		+
	      	"COMPILED|@||"	+
	      	"CANVAS2D V"	+ MA_XC2D()	+ "|"		+
	      	"PUREBASIC V"	+ MA_XPB()	+ "||||"	+
	      	"# THE GAME TASK #||"		+
	      	"SHOOT ALL TARGETS DOWN WITH|"	+
	      	"A BULLSEYE TO GET BONUSPOINTS||"+
	      	"SHOOT THE TARGET RIGHT IN THE MIDDLE OF|"+
	      	"THE BULLSEYE TO GET +100 BONUSPOINTS||"	+
	      	"SHOT THE LEMMING FOR +5 EXTRAPOINTS|"	+
	      	"SHOT THE ZOMBIE IN THE HEAD +15 POINTS|"	+
	      	"SHOT THE RAT FOR +25 EXTRAPOINTS|"		+
	      	"SHOT THE BEE FOR +50 EXTRAPOINTS||||"	+
	      	"F1:   RESET HIGHSCORE|"	+
	      	"F4:   MUSIC ON/OFF   |"	+
	      	"F5:   UN/PAUSE       |"	+
	      	"CTRL: MOUSEBUTTON    |"	+
	      	"ESC:  ABORT OR EXIT  ||||"	+
	      	"SOME GRAPHICS, MUSIC AND SAMPLES|"	+
	      	"RIPPED FROM THE AMIGA GAMES:||"+
	      	"TAKE EM OUT BY ARTRONIC / SAICON 1989|"+
	      	"LEMMINGS BY DMA / PSYGNOSIS 1991|"+
	      	"APIDYA BY PLAY BYTE / KAIKO 1992||"+
	      	"AMIGA MUSIC BY TOMMY GARDH|"	+
	      	"CONVERTED WITH OPENMPT||||"	+
	      	"FOR MORE STUFF VISIT US AT|"	+
	      	"TESTAWARE.WORDPRESS.COM||||"	+
	      	"OVER AND OUT"

EndDataSection
; IDE Options = PureBasic 6.30 (Windows - x86)
; Folding = AAAAAAAAAAA-
; Optimizer
; SharedUCRT
; UseIcon = gfx\Cursor.ico
; Executable = ShootEmOut_x86.exe
; CompileSourceDirectory
; IncludeVersionInfo
; VersionField0 = 1,1,0,0
; VersionField2 = Testaware
; VersionField3 = Shoot Em Out
; VersionField4 = 1.10
; VersionField14 = https://testaware.wordpress.com
; VersionField15 = VOS_DOS
; AddResource = gfx\Cursor.rc