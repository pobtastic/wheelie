; Copyright Microsphere 1983, 2026 ArcadeGeek LTD.
; NOTE: Disassembly is Work-In-Progress.
; Label naming is loosely based on Action_ActionName_SubAction e.g.
; Print_HighScore_Loop.

> $4000 @rom
> $4000 @start
> $4000 @expand=#DEF(#POKE()(anchor,text) #LINK(Pokes#$anchor)($text))
> $4000 @expand=#DEF1(#SKOOLKID(addr,anchor=0)(name)#HTML(<a rel="noopener nofollow" href="https://skoolkit.ca/disassemblies/rom/#IF({{mode[base]}}==16)(hex/)asm/#IF({{mode[base]}}==16)(#EVAL({addr},16,4),#EVAL({addr})).html#IF({anchor})(#CHR(35)#IF({{mode[base]}}==16)(#EVAL({anchor},16,4),#EVAL({anchor})))">){name}#HTML(</a>))
> $4000 @expand=#DEF(#COLOUR(id)#LET(ink=$id&$07)#IF({ink}>=$00)(INK: #MAP({ink})(UNKNOWN,0:BLACK,1:BLUE,2:RED,3:MAGENTA,4:GREEN,5:CYAN,6:YELLOW,7:WHITE)), #LET(paper=$id>>$03&$07)#IF({paper}>=$00)(PAPER: #MAP({paper})(UNKNOWN,0:BLACK,1:BLUE,2:RED,3:MAGENTA,4:GREEN,5:CYAN,6:YELLOW,7:WHITE))#LET(bright=$id&$40)#IF({bright}>$00)( (BRIGHT))#LET(flash=$id&$80)#IF({flash}>$00)( (FLASH: ON)))
> $4000 @expand=#DEF(#INK(id)#LET(bright=$id&$40)#LET(flash=$id&$80)#LET(ink=$id&$07)#IF({ink}>=$00)(#MAP({ink})(UNKNOWN,0:BLACK,1:BLUE,2:RED,3:MAGENTA,4:GREEN,5:CYAN,6:YELLOW,7:WHITE))#IF({bright}>$00)( (BRIGHT))#IF({flash}>$00)( (FLASH: ON)))
> $4000 @expand=#DEF(#IMG()(path,alt) #HTML(<img alt="$alt" src="../#IF({vars[pub]}>2)(../)images/$path.png"/>))
> $4000 @expand=#DEF(#CRASHSTEP(addr,start,col,x,y,w,h)#LET(move=#PEEK($addr+1))#LET(row=6)#FOR($start,$addr,2)(p,#LET(row={row}+(#PEEK(p+1)&64)/64-(#PEEK(p+1)&128)/128))Sprite #N(#PEEK($addr)), with a delay of #N({move}&15).#IF({move}&128)( Moves up one row.)#IF({move}&64)( Moves down one row.)#IF({move}&32)( Scrolls the playarea left.)#IF({move}&16)( Scrolls the playarea right.) #UDGTABLE(default,centre) { #PUSHS #POKES16384,0,6912 #SIM(start=27456,stop=27459,a=#PEEK($addr),bc=7,de={row}*256+$col,sp=24560)#SCR2,$x,$y,$w,$h(crash-$addr*) #POPS } UDGTABLE#)
> $4000 @expand=#DEF(#CRASHANIMATION(start,steps)#FRAMES#((#FOR($start,$start+$steps*2-2,2)||p|crash-p,#EVAL((#PEEK(p+1)&15)*2+2)|;||))(crash-$start-animation))
> $4000 @expand=#DEF(#ROUTE(n)#R(47872+$n*4)(#N$n)#LET(exit=#PEEK(47874+$n*4))#IF({exit}&128)( (up a row))#IF({exit}&64)( (down a row)))
> $4000 @expand=#DEF(#ROUTES(addr)#LET(down=#PEEK($addr))#LET(ahead=#PEEK($addr+1))#LET(up=#PEEK($addr+2))#IF({down}=={ahead}&&{ahead}=={up})(always #ROUTE({ahead}),down for #ROUTE({down}); neither for #ROUTE({ahead}); up for #ROUTE({up})))

b $4000 Loading Screen
N $4000 #UDGTABLE { =h Wheelie Loading Screen. } { #SCR$02(loading) } UDGTABLE#
@ $4000 label=Loading
  $4000,$1800,$20 Pixels.
  $5800,$0300,$20 Attributes.

i $5B00

c $5D11 Game Entry Point
@ $5D11 label=GameEntryPoint
D $5D11 Moves the game from where it was loaded to where it runs, and then
. starts it.
  $5D11,$04 Set #REGsp to #N$FFFF.
N $5D15 The game was loaded along with the BASIC program, so find the end of it
. from the start of the program. It's copied backwards from the end, as it's
. moving up in memory and the two places overlap.
  $5D15,$03 Fetch the start of the BASIC program from *#SKOOLKID$5C53(PROG).
  $5D18,$03 Set #REGbc to the distance to the last byte of the game, #N$9B94.
  $5D1B,$03 Point #REGde at the last byte of where the game runs, #R$FE00.
  $5D1E,$01 Point #REGhl at the last byte of the game.
  $5D1F,$03 Set a counter in #REGbc of #N$9A01 bytes, which is everything from
. #R$6400 to #R$FE00.
  $5D22,$02 Move the code into place.
  $5D24,$03 Jump to #R$6D1E.

u $5D27
B $5D27,$0138,$08
N $5E5F The game is first loaded here. #R$5D11 then copies all of it to where it
. runs, which starts from #R$6400, but nothing overwrites this part of the
. original. It is identical to the first #N$05A1 bytes from #R$6400 onwards.
B $5E5F,$05A1,$08

c $6400 Get Random Number
@ $6400 label=GetRandomNumber
R $6400 O:A Random number
N $6400 Random numbers are just data pulled from #R$7900 (sequentially).
  $6400,$01 Stash #REGhl on the stack.
  $6401,$03 Point #REGhl at the next random number, using *#R$781E.
  $6404,$01 Fetch the random number.
  $6405,$03 Move to the next random number, and jump to #R$640F if it's still in
. the same page.
  $6408,$01 Move to the next page.
  $6409,$04 Jump to #R$640F if this isn't page #N($7C), which is just past the
. end of the table.
N $640D That was the last of the random numbers, so start again from the
. beginning.
  $640D,$02 Set the page back to #N$79.
N $640F Remember the position for next time.
@ $640F label=UpdateRandomNumberSeed
  $640F,$03 Write the position of the next random number to *#R$781E.
  $6412,$01 Restore #REGhl from the stack.
  $6413,$01 Return.

c $6414 Set Random Number Seed
@ $6414 label=SetRandomNumberSeed
D $6414 Uses the frame counter to pick a random place to start from in #R$7900.
  $6414,$03 Fetch *#SKOOLKID$5C78(FRAMES).
  $6417,$01 Fetch the high byte of the frame counter.
  $6418,$02,b$01 Keep only bits 0-1.
  $641A,$02 Jump to #R$641D if this isn't zero.
  $641C,$01 Use #N$01 instead of zero.
N $641D Convert this to a page from #N$79 to #N$7B.
@ $641D label=SkipNonZero
  $641D,$03 Add #N($78), and store the page in #REGh.
  $6420,$03 Write the position to *#R$781E.
  $6423,$01 Return.

c $6424 Copy Level Data to Level Buffer
@ $6424 label=CopyLevelDataToBuffer
R $6424 HL Source data pointer
R $6424 DE Destination buffer pointer
  $6424,$02 Set a counter in #REGc for #N$05 rows to copy.
N $6426 Copy one row of the section.
@ $6426 label=CopyLevelDataToBuffer_CopyRow
  $6426,$02 Set a counter in #REGb for #N$20 bytes per row.
@ $6428 label=CopyLevelDataToBuffer_CopyByte
  $6428,$01 Fetch a terrain byte from the source data.
  $6429,$01 Move to the next source data byte.
  $642A,$01 Write the byte to the destination buffer.
  $642B,$01 Move to the next destination buffer position.
  $642C,$02 Decrease the bytes-per-row counter by one and loop back to #R$6428
. until the whole row has been copied.
N $642E Handle updating the destination pointer positioning after each row.
  $642E,$01 Step back one position.
  $642F,$01 Align to a #N$20 byte boundary.
M $6430,$02 Keep only the upper 3 bits of the #REGe co-ordinate.
  $6430,$02,b$01 Keep only bits 5-7.
  $6432,$01 Reset to the start of the current #N$20 byte block.
  $6433,$01 Move down one row.
  $6434,$01 Decrease the row counter by one.
  $6435,$02 Jump back to #R$6426 until all the rows have been copied.
N $6437 Adjust the destination pointer after copying a complete #N$05x#N$20
. block.
  $6437,$02 Move to the next block horizontally.
  $6439,$01 Load the new horizontal position into #REGe.
  $643A,$01 Return if #REGe wrapped around to #N$00 (we reached the end of the
. buffer).
N $643B Move the destination pointer back up #N$05 rows to the original
. vertical position.
  $643B,$04 Subtract #N$05 from the high byte of the destination pointer.
  $643F,$01 Return.

c $6440 Join Level Sections
@ $6440 label=JoinLevelSections
D $6440 Joins up the ground between each section of the level. The path can
. leave a section, and enter the next, on any one of three rows, so #R$B400 has
. a join for each of the #N$09 combinations.
  $6440,$02 Start with the #N$0A random sections.
  $6442,$01 No operation.
  $6443,$01 Store this in #REGc.
  $6444,$01 This isn't needed, as #REGb is overwritten before it's used.
  $6445,$01 Add one, as #N$0C sections have #N$0B joins between them.
  $6446,$03 Point #REGhl at the third row of the first section, two columns from
. its right-hand side, #R$9E00(#N$A01E).
N $6449 Find the row which the path leaves this section on. The path is block
. #N($01), so taking one off gives zero. This spoils the level buffer, but the
. join overwrites it.
@ $6449 label=JoinLevelSections_Loop
  $6449,$01 Stash the level buffer position on the stack.
  $644A,$03 Point #REGde at the joins which leave on the third row, #R$B400.
  $644D,$01 Take one off the block on the third row.
  $644E,$02 Jump to #R$6458 if the path leaves on the third row.
  $6450,$02 Move to the joins which leave on the fourth row, #R$B424.
  $6452,$01 Move down one row.
  $6453,$01 Take one off the block on the fourth row.
  $6454,$02 Jump to #R$6458 if the path leaves on the fourth row.
  $6456,$02 The path must leave on the fifth row, so move to those joins
. instead, #R$B448.
N $6458 Find the row which the path enters the next section on.
@ $6458 label=JoinLevelSections_FindNextSection
  $6458,$02 Restore the level buffer position from the stack, but keep a copy
. there.
  $645A,$02 Move right two columns, to the start of the next section.
  $645C,$02 Jump to #R$6462 if this is still in the same group of #N$05 rows.
  $645E,$04 Move down to the other group of #N$05 rows.
N $6462 This is the start of the next section. The path is block #N($01) again.
@ $6462 label=JoinLevelSections_TestEntry
  $6462,$01 Move right to the second column.
  $6463,$02 Set #REGa to zero if the path enters on the third row, which is also
. the offset of the join to use.
  $6465,$02 Jump to #R$6470 if the path enters on the third row.
  $6467,$01 Move down one row.
  $6468,$02 Set the zero flag if the path enters on the fourth row.
  $646A,$02 Set the offset to the second join (#N$0C).
  $646C,$02 Jump to #R$6470 if the path enters on the fourth row.
  $646E,$02 The path must enter on the fifth row, so set the offset to the third
. join (#N$18).
N $6470 Copy the join to the level buffer. It's three columns wide and four rows
. tall, and is stored a column at a time.
@ $6470 label=JoinLevelSections_SetSource
  $6470,$02 Add the offset to the join address.
  $6472,$01 Restore the level buffer position from the stack.
  $6473,$01 Move up to the second row.
  $6474,$02 Set a counter in #REGb of #N$04 rows.
@ $6476 label=JoinLevelSections_LeftLoop
  $6476,$02 Copy a block to the level buffer.
  $6478,$01 Move down one row.
  $6479,$01 Move to the next block of the join.
  $647A,$02 Decrease the row counter by one and loop back to #R$6476 until the
. first column is done.
N $647C The second column is the last one in this section.
  $647C,$04 Move back up to the second row.
  $6480,$01 Move right one column.
  $6481,$02 Set a counter in #REGb of #N$04 rows.
@ $6483 label=JoinLevelSections_MiddleLoop
  $6483,$02 Copy a block to the level buffer.
  $6485,$01 Move down one row.
  $6486,$01 Move to the next block of the join.
  $6487,$02 Decrease the row counter by one and loop back to #R$6483 until the
. second column is done.
N $6489 The third column is the first one in the next section.
  $6489,$01 Move down one more row, to the second row of the other group of
. #N$05 rows.
  $648A,$01 Move right one column.
  $648B,$02 Jump to #R$6491 if the next section is in the other group of #N$05
. rows.
  $648D,$04 It isn't, so move back up #N$05 rows.
N $6491 This is now the first column of the next section.
@ $6491 label=JoinLevelSections_Right
  $6491,$02 Set a counter in #REGb of #N$04 rows.
@ $6493 label=JoinLevelSections_RightLoop
  $6493,$02 Copy a block to the level buffer.
  $6495,$01 Move down one row.
  $6496,$01 Move to the next block of the join.
  $6497,$02 Decrease the row counter by one and loop back to #R$6493 until the
. third column is done.
N $6499 Move on to the end of the next section.
  $6499,$03 Move back up to the third row.
  $649C,$04 Move right #N$1E columns.
  $64A0,$01 Decrease the join counter by one.
  $64A1,$02 Jump back to #R$6449 until all the sections are joined up.
  $64A3,$01 Return.

u $64A4

c $64AA Level Object Placement And Special Terrain Generation
@ $64AA label=ObjectPlacement_SpecialTerrain
N $64AA Search the level buffer for special terrain markers (#N$32) and replace
. with objects/ terrain.
  $64AA,$03 Point #REGhl at #R$9E00.
  $64AD,$03 Set the length of the level buffer in #REGbc (#N$0A00 bytes).
@ $64B0 label=ObjectPlacement_SpecialTerrain_Loop
  $64B0,$04 Search for the next #N$32 marker in the level buffer.
  $64B4,$03 Return if no more markers were found.
N $64B7 A marker was found.
  $64B7,$02 Stash the level buffer position and buffer counter on the stack.
  $64B9,$01 Clear #REGa.
  $64BA,$02 No operation.
  $64BC,$02 Set a counter in #REGb for #N$04 bytes to process.
  $64BE,$01 Set the chance of placing simple terrain in #REGe to zero.
  $64BF,$01 Move back to the marker, as the search stops just past it.
N $64C0 This picks between an object and simple terrain at random, but simple
. terrain is never picked because its chance is always zero.
  $64C0,$03 Call #R$6400.
  $64C3,$02,b$01 Keep only bits 0-2.
  $64C5,$03 Jump to #R$64F4 if this is lower than the chance of simple terrain.
N $64C8 Generate terrain/ object from the data table.
N $64C8 This part of the routine takes a random number between #N$00-#N$07 and
. uses it to fetch terrain data:
.
. #TABLE(default,centre,centre,centre)
. { =h Random Number | =h Calculation | =h Address }
. #FOR$00,$07,$01,$04(x,{ #Nx | #N((x*$06)+$6C) | #R(((x*$06)+$6C)+$B4*$100) })
. TABLE#
  $64C8,$03 Call #R$7088, which only picks from the first two on the second row
. of a section.
  $64CB,$02,b$01 Keep only bits 0-2.
N $64CD Point #REGde at this object in #R$B46C. Each one is #N$06 bytes long.
  $64CD,$07 Set the low byte to #N$6C + (random number * #N$06).
  $64D4,$02 Set the high byte to #N$B4.
N $64D6 Copy a byte of the #N$04 bytes of object data into the level buffer.
@ $64D6 label=PlaceObjectData
  $64D6,$01 Fetch an object data byte.
  $64D7,$01 Write the object data byte into the level buffer.
  $64D8,$01 Move to the next object data byte.
  $64D9,$01 Move to the next position in the level buffer.
  $64DA,$02 Decrease the byte counter by one and loop back to #R$64D6 until all
. the object data bytes have been written into the level buffer.
N $64DC Check if the object has a vertical component.
  $64DC,$04 Jump to #R$64F9 if the current data byte is zero (no vertical
. component).
N $64E0 Place the vertical component of the object. This is two blocks on the
. row below, under the middle of the object.
  $64E0,$03 Move back to the second column of the object.
  $64E3,$01 Move down one row.
  $64E4,$02 Set a counter in #REGb of #N$02 blocks.
@ $64E6 label=PlaceVerticalComponent
  $64E6,$02 Check if there's already terrain here.
  $64E8,$01 Fetch the block for this position.
  $64E9,$02 Jump to #R$64ED if this position is empty.
  $64EB,$02 Add #N$02 to the block, for the version which joins the terrain
. that's already here.
N $64ED Place the block.
@ $64ED label=PlaceVerticalByte
  $64ED,$01 Write the block to the level buffer.
  $64EE,$01 Move right one column.
  $64EF,$01 Move to the next block of the object.
  $64F0,$02 Decrease the block counter by one and loop back to #R$64E6 until
. both blocks have been placed.
  $64F2,$02 Jump to #R$64F9.
N $64F4 Place simple terrain (block type: #N$01).
@ $64F4 label=PlaceSimpleTerrain_Loop
  $64F4,$02 Write block type #N$01 to the level buffer pointer.
  $64F6,$01 Move to the next buffer position.
  $64F7,$02 Decrease the byte counter by one and loop back to #R$64F4 until all
. bytes have been written into the buffer.
N $64F9 Continue searching for the next terrain markers.
@ $64F9 label=ObjectPlacement_SpecialTerrain_Next
  $64F9,$02 Restore the buffer counter and level buffer position from the stack.
  $64FB,$02 Jump to #R$64B0.

u $64FD

c $6500 Initialise Level
@ $6500 label=InitialiseLevel
D $6500 Builds a level in #R$9E00. This is #N$0C sections long: the same section
. at each end, with #N$0A picked at random in between.
N $6500 #PUSHS #UDGTABLE {
. #SIM(start=$6CAA,stop=$6562)#SCR$02(level-1)
. } UDGTABLE# #POPS
  $6500,$03 Point #REGde at #R$9E00.
  $6503,$03 Point #REGhl at the first section, #R$8960.
  $6506,$03 Call #R$6424.
N $6509 Clear the ground from columns #N$01 to #N($0A), and finish it with a
. wall.
  $6509,$03 Point #REGhl at the fourth row of the first section,
. #R$A100(#N$A101).
  $650C,$02 Set a counter in #REGb of #N$0A columns.
@ $650E label=InitialiseLevel_ClearStartLoop
  $650E,$02 Clear this position.
  $6510,$01 Move up one row.
  $6511,$02 Clear the position above it as well.
  $6513,$01 Move back down to the row.
  $6514,$01 Move right one column.
  $6515,$02 Decrease the column counter by one and loop back to #R$650E until
. all the columns are clear.
  $6517,$02 Place the wall for the start of the level (block #N$23).
N $6519 Fill the middle of the level with random sections.
  $6519,$01 Switch to the shadow registers.
  $651A,$02 Set a counter of #N$0A sections.
  $651C,$01 No operation.
  $651D,$01 Store the section counter in #REGb'.
@ $651E label=InitialiseLevel_PageLoop
  $651E,$01 Switch back to the normal registers.
  $651F,$03 Call #R$6400.
  $6522,$02,b$01 Keep only bits 0-4, for a random number between #N$00 and
. #N$1F.
N $6524 Each section is #N($00A0,$04,$04) bytes, so multiply the random number
. by this to find it.
  $6524,$04 Multiply the random number by #N$05.
  $6528,$03 Rotate this right three positions, which is the same as multiplying
. by #N$20 but with the high and low bytes in one register.
  $652B,$01 Keep a copy of this in #REGl.
  $652C,$02,b$01 Keep only bits 0-4, which are the high byte of the offset.
  $652E,$02 Add the high byte of the second section, #R$8A00.
  $6530,$01 Store this in #REGh.
  $6531,$01 Fetch the copy of the offset.
  $6532,$02,b$01 Keep only bits 5-7, which are the low byte of the offset.
  $6534,$01 Complete the address of the section in #REGhl.
  $6535,$03 Call #R$6424.
  $6538,$01 Switch to the shadow registers.
  $6539,$02 Decrease the section counter by one and loop back to #R$651E until
. all the sections have been added.
N $653B Finish with the same section that the level started with.
  $653B,$01 Switch back to the normal registers.
  $653C,$03 Point #REGhl at the first section, #R$8960.
  $653F,$03 Call #R$6424.
N $6542 Clear the ground from the end of the level too. #REGde points just after
. the last section, so work back to its fourth row.
  $6542,$01 Fetch the low byte of the level buffer position.
  $6543,$03 Set the offset to the fourth row, at column #N$14 of the last
. section.
  $6546,$03 Jump to #R$654B if the last section wasn't at the right-hand side of
. the level buffer.
  $6549,$02 Change the offset to #N$FEF4 (minus #N$010C), as #REGde has already
. moved on to the next #N$05 rows.
N $654B Clear the last #N$0A columns, in the same way as at the start.
@ $654B label=InitialiseLevel_WriteEnd
  $654B,$01 Add the offset to the level buffer position.
  $654C,$02 Place the wall for the end of the level (block #N$22).
  $654E,$02 Set a counter in #REGb of #N$0A columns.
@ $6550 label=InitialiseLevel_ClearEndLoop
  $6550,$01 Move right one column.
  $6551,$02 Clear this position.
  $6553,$01 Move up one row.
  $6554,$02 Clear the position above it as well.
  $6556,$01 Move back down to the row.
  $6557,$02 Decrease the column counter by one and loop back to #R$6550 until
. all the columns are clear.
N $6559 The ground is ready, so add everything which goes on it.
  $6559,$03 Call #R$6440.
  $655C,$03 Call #R$64AA.
  $655F,$03 Call #R$7200.
  $6562,$01 Return.

u $6563

c $6564 Prepare Scroll Data
@ $6564 label=PrepareScrollData
D $6564 Fetches the column of terrain patterns which is about to scroll on to
. the screen.
R $6564 A Scroll phase
R $6564 B Direction: #N$01 for left, or #N$FF for right
R $6564 DE Position in the level of the terrain block at the top of the column
R $6564 O:DE' Points to the pattern for the top row of the playarea
R $6564 O:B' Number of character rows in the playarea
N $6564 Each terrain block has #N$08 columns of #N$04 patterns, and the scroll
. phase picks the column.
  $6564,$03 Store the scroll phase * #N$04 in #REGc, for the position of the
. column within the block.
  $6567,$01 Switch to the shadow registers.
  $6568,$03 Set a counter in #REGb' of #N$05 terrain blocks. #REGc' is set to
. #N($FF), so that the copying below never changes #REGb'.
  $656B,$03 Point #REGde' at #R$7800.
N $656E Find the data for this terrain block, which is #R$8000 + (block * #N$20)
. + the position of the column.
@ $656E label=PrepareScrollData_Loop
  $656E,$01 Switch back to the normal registers.
  $656F,$01 Fetch the terrain block.
  $6570,$01 Move down one row in the level.
  $6571,$03 Rotate the block number right three times. This is the same as
. multiplying it by #N($20), but with the high and low bytes swapped around.
  $6574,$01 Keep a copy of this in #REGl.
  $6575,$02,b$01 Keep only bits 0-4, which are the high byte.
  $6577,$03 Add the high byte of #R$8000, and store this in #REGh.
  $657A,$01 Fetch the copy of the rotated block number.
  $657B,$02,b$01 Keep only bits 5-7, which are the low byte.
  $657D,$01 Add the position of the column.
  $657E,$01 Store this in #REGl.
  $657F,$01 Stash the data address on the stack.
  $6580,$01 Switch to the shadow registers.
  $6581,$01 Restore the data address from the stack into #REGhl'.
  $6582,$08 Copy the #N$04 patterns for this column to the buffer.
  $658A,$02 Decrease the terrain block counter by one and loop back to #R$656E
. until the whole column has been copied.
N $658C #REGde' now points to #R$7814, so keep track of this scroll for #R$67E9.
  $658C,$03 Add one to *#R$7814.
  $658F,$01 Move on to #R$7815.
  $6590,$01 Fetch the total.
  $6591,$01 Switch back to the normal registers.
  $6592,$01 Add the direction.
  $6593,$01 Switch to the shadow registers.
  $6594,$01 Write the total back to *#R$7815.
N $6595 The playarea is only #N$10 rows tall, so skip the first two of the #N$14
. patterns.
  $6595,$02 Point #REGde' at #R$7802.
  $6597,$02 Set a counter in #REGb' of #N$10 character rows.
  $6599,$01 Switch back to the normal registers.
  $659A,$01 Return.

u $659B

c $659C Scroll Playarea Left
@ $659C label=ScrollPlayarea_Left
D $659C #HTML(Scrolls the playarea #N$04 pixels to the left using
. <code>RLD</code> instructions, and draws the new terrain at the right-hand
. edge.)
  $659C,$03 Fetch the current position in the level from *#R$7817.
  $659F,$02 Copy the level position into #REGde.
N $65A1 There are #N$08 steps to each terrain block, so only move on to the next
. block when the phase goes back to #N$00.
  $65A1,$03 Fetch the scroll phase from *#R$7819.
  $65A4,$01 Keep a copy of the scroll phase in #REGc.
  $65A5,$01 Move on to the next phase.
  $65A6,$02,b$01 Keep only bits 0-2.
  $65A8,$03 Write the new scroll phase back to *#R$7819.
  $65AB,$02 Jump to #R$65B7 if this is still the same terrain block.
  $65AD,$01 Move one terrain block to the right.
  $65AE,$02 Jump to #R$65B4 if this is still the same level section.
  $65B0,$04 Add #N$05 to #REGh to move to the next level section, as each one is
. #N$05 rows of #N$0100 terrain blocks.
N $65B4 Store the new position in the level.
@ $65B4 label=ScrollPlayarea_StorePointer
  $65B4,$03 Write #REGhl to *#R$7817.
N $65B7 Fetch the column of terrain which is about to appear. The playarea is
. #N$08 terrain blocks wide, so it's #N$08 blocks on from the original position.
@ $65B7 label=ScrollPlayarea_UpdateColumnPointer
  $65B7,$04 Add #N$08 to the low byte of the level position.
  $65BB,$02 Jump to #R$65C1 if this is still the same level section.
  $65BD,$04 Add #N$05 to #REGd to move to the next level section.
N $65C1 Both of the positions are ready, so fetch the new column of patterns.
@ $65C1 label=ScrollPlayarea_SetupScroll
  $65C1,$01 Set #REGa to the original scroll phase, which picks the column
. within the terrain block.
  $65C2,$02 Set #REGb to #N($01), for scrolling left.
  $65C4,$03 Call #R$6564.
N $65C7 Start from the right-hand edge of the screen, as each byte passes its
. left half on to the byte before it.
  $65C7,$03 Point #REGhl at #N$401F (screen buffer).
  $65CA,$02 Copy the screen position into #REGde.
  $65CC,$01 Switch to the shadow registers.
N $65CD #REGde' points to the new terrain patterns, and #REGb' counts the #N$10
. character rows of the playarea.
@ $65CD label=ScrollPlayarea_ProcessRows
  $65CD,$01 Fetch the pattern number for this character row.
  $65CE,$01 Move on to the next pattern number.
  $65CF,$05 Point #REGhl' at the pattern, which is #R$7C00 plus the pattern
. number * #N$04.
  $65D4,$01 Switch back to the normal registers.
N $65D5 Scroll one character row. Only every other pixel line is used, so there
. are #N$04 lines in each row.
  $65D5,$02 Set a counter in #REGb for #N$04 pixel lines.
@ $65D7 label=ScrollCharacterRow_Left
  $65D7,$01 Switch to the shadow registers.
  $65D8,$01 Fetch the new pixels for this line from the pattern.
  $65D9,$01 Move on to the next line of the pattern.
  $65DA,$01 Switch back to the normal registers.
  $65DB,$5F #HTML(Shift all #N$20 bytes of this line #N$04 pixels to the left,
. from right to left. Each <code>RLD</code> moves the pixels in #REGa into the
. byte, and leaves the pixels which fall off the other side in #REGa for the
. next byte.)
  $663A,$01 Move back to the right-hand edge of the screen.
  $663B,$02 Move down two pixel lines.
  $663D,$02 Decrease the line counter by one and loop back to #R$65D7 until this
. character row is done.
  $663F,$05 Move down one character row.
  $6644,$02 Jump to #R$6648 if this is still the same third of the screen.
  $6646,$02 Move to the middle third of the screen, #N$48.
N $6648 Move on to the next character row.
@ $6648 label=ScrollPlayarea_NextRow
  $6648,$01 Update the high byte of the screen position.
  $6649,$01 Switch to the shadow registers.
  $664A,$02 Decrease the row counter by one and loop back to #R$65CD until the
. whole playarea has scrolled.
  $664C,$01 Switch back to the normal registers.
  $664D,$01 Return.

u $664E

c $6650 Scroll Playarea Right
@ $6650 label=ScrollPlayarea_Right
D $6650 #HTML(Scrolls the playarea #N$04 pixels to the right using
. <code>RRD</code> instructions, and draws the new terrain at the left-hand
. edge.)
  $6650,$03 Fetch the current position in the level from *#R$7817.
N $6653 There are #N$08 steps to each terrain block, so only move back to the
. previous block when the phase is already #N$00.
  $6653,$06 Jump to #R$6667 if *#R$7819 is not zero.
  $6659,$04 Jump to #R$6661 if this isn't the first terrain block of the level
. section.
  $665D,$04 Take #N$05 off #REGh to move to the previous level section, as each
. one is #N$05 rows of #N$0100 terrain blocks.
N $6661 Store the new position in the level.
@ $6661 label=ScrollPlayarea_DecreasePointer
  $6661,$01 Move one terrain block to the left.
  $6662,$03 Write #REGhl to *#R$7817.
  $6665,$02 Set the phase to #N($08), so that it becomes #N$07 below.
N $6667 Fetch the column of terrain which is about to appear.
@ $6667 label=ScrollPlayarea_DecreasePhase
  $6667,$01 Move back to the previous phase.
  $6668,$03 Write the new scroll phase back to *#R$7819.
  $666B,$02 Copy the level position into #REGde.
  $666D,$02 Set #REGb to #N$FF (-#N$01), for scrolling right.
  $666F,$03 Call #R$6564.
N $6672 Start from the left-hand edge of the screen, as each byte passes its
. right half on to the byte after it.
  $6672,$03 Point #REGhl at #N$4000 (screen buffer).
  $6675,$02 Copy the screen position into #REGde.
  $6677,$01 Switch to the shadow registers.
N $6678 #REGde' points to the new terrain patterns, and #REGb' counts the #N$10
. character rows of the playarea.
@ $6678 label=ScrollPlayarea_ProcessRows_Right
  $6678,$01 Fetch the pattern number for this character row.
  $6679,$01 Move on to the next pattern number.
  $667A,$05 Point #REGhl' at the pattern, which is #R$7C00 plus the pattern
. number * #N$04.
  $667F,$01 Switch back to the normal registers.
N $6680 Scroll one character row. Only every other pixel line is used, so there
. are #N$04 lines in each row.
  $6680,$02 Set a counter in #REGb for #N$04 pixel lines.
@ $6682 label=ScrollCharacterRow_Right
  $6682,$01 Switch to the shadow registers.
  $6683,$01 Fetch the new pixels for this line from the pattern.
  $6684,$01 Move on to the next line of the pattern.
  $6685,$01 Switch back to the normal registers.
  $6686,$5F #HTML(Shift all #N$20 bytes of this line #N$04 pixels to the right,
. from left to right. Each <code>RRD</code> moves the pixels in #REGa into the
. byte, and leaves the pixels which fall off the other side in #REGa for the
. next byte.)
  $66E5,$01 Move back to the left-hand edge of the screen.
  $66E6,$02 Move down two pixel lines.
  $66E8,$02 Decrease the line counter by one and loop back to #R$6682 until this
. character row is done.
  $66EA,$05 Move down one character row.
  $66EF,$02 Jump to #R$66F3 if this is still the same third of the screen.
  $66F1,$02 Move to the middle third of the screen, #N$48.
N $66F3 Move on to the next character row.
@ $66F3 label=ContinueScreenScroll_Right
  $66F3,$01 Update the high byte of the screen position.
  $66F4,$01 Switch to the shadow registers.
  $66F5,$02 Decrease the row counter by one and loop back to #R$6678 until the
. whole playarea has scrolled.
  $66F7,$01 Switch back to the normal registers.
  $66F8,$01 Return.

u $66F9

c $6700 Fill New Attribute Column
@ $6700 label=FillNewAttributeColumn
D $6700 Fills the edge column which has been newly placed on the screen.
  $6700,$03 Point #REGde at the new column of terrain data, #R$7802.
  $6703,$02 Set a counter in #REGb to process #N$10 rows.
N $6705 The terrain pattern decides the colour.
@ $6705 label=FillNewAttributeColumn_Loop
  $6705,$01 Read the terrain data into #REGa.
  $6706,$01 Move to the next column of terrain data.
  $6707,$02 Set the default colour in #REGc to #INK$04.
  $6709,$08 Jump to #R$6722 if the terrain byte is lower than #N($0F), or is
. #N$90 or higher.
  $6711,$01 Increment the colour byte in #REGc by one (to #INK$05).
  $6712,$04 Jump to #R$6722 if the terrain byte is lower than #N$3D.
  $6716,$01 Increment the colour byte in #REGc by one (to #INK$06).
  $6717,$04 Jump to #R$6722 if the terrain byte is lower than #N$51.
  $671B,$02 Set the colour in #REGc to #INK$02.
  $671D,$04 Jump to #R$6722 if the terrain byte is lower than #N$6F.
  $6721,$01 Increment the colour byte in #REGc by one (to #INK$03).
N $6722 The colour has been picked, so use it.
@ $6722 label=SetNewAttributeColumn_Colour
  $6722,$01 Write the attribute byte in #REGc to the attribute buffer pointer.
N $6723 Move down to the next row in the same column.
N $6723 This is quite clever, and very subtle. It's probably easier here to
. show examples:
. #TABLE(default,centre,centre)
. { =h Input in #REGhl | =h +#N$20 Bytes }
. #FOREACH($581F,$583F,$58DF,$58FF)(n,{ #Nn | #SIM(start=$6723,stop=$672A,hl=n)#N({sim[HL]}) })
. TABLE#
. From a quick glance, the following code looks pretty straight-forward, just a
. little strange: #REGl = #REGl + #N($20), then #REGh = #REGh + carry - #REGl.
.
. The cleverness here is with the carry flag and the ZX Spectrum attribute
. buffer layout.
.
. #HTML(When adding #N$20 to #REGl any overflow past #N$FF causes the carry
. flag to be set and this moves into the next page of attribute memory. The
. <code>SUB #REGl</code> instruction then removes the low byte from the high
. byte calculation, leaving just the original high byte + the carry flag.)
  $6723,$04 Move #REGl down one row, by adding #N$20.
  $6727,$03 Add the carry to #REGh.
  $672A,$02 Decrease the row counter by one and loop back to #R$6705 until all
. the rows have been processed.
  $672C,$01 Return.

u $672D

c $672E Scroll Playarea Attributes Left
@ $672E label=ScrollAttributes_Left
D $672E Scrolls the playarea attribute buffer left by one column to match the
. pixel scrolling. This keeps the colours aligned with the screen content when
. it's scrolling horizontally.
  $672E,$03 Set the source address in #REGhl to #N$5801 (attribute buffer).
  $6731,$03 And the destination address in #REGde to #N$5800 (attribute buffer).
  $6734,$02 Set a counter in #REGb to process #N$10 rows.
@ $6736 label=ScrollAttributes_Left_RowLoop
  $6736,$02 Set #REGc to #N($FF), so that copying the row can't change the row
. counter in #REGb.
  $6738,$3E Copy #N$1F bytes per row. This shifts the entire row left by #N$01
. position.
  $6776,$01 Skip the last column of the source row.
  $6777,$01 Skip the last column of the destination row.
  $6778,$02 Decrease the row counter by one and loop back to #R$6736 until all
. of the rows have been processed.
  $677A,$03 Point #REGhl at the top of the right-hand column, #N$581F (attribute
. buffer).
  $677D,$03 Jump to #R$6700.

u $6780

c $678C Scroll Playarea Attributes Right
@ $678C label=ScrollAttributes_Right
D $678C Scrolls the playarea attribute buffer right by one column to match the
. pixel scrolling. This keeps the colours aligned with the screen content when
. it's scrolling horizontally.
  $678C,$03 Set the source address in #REGhl to #N$59FE (attribute buffer).
  $678F,$03 And the destination address in #REGde to #N$59FF (attribute buffer).
  $6792,$02 Set a counter in #REGb to process #N$10 rows.
@ $6794 label=ScrollAttributes_Right_RowLoop
  $6794,$02 Set #REGc to #N($FF), so that copying the row can't change the row
. counter in #REGb.
  $6796,$3E Copy #N$1F bytes per row. This shifts the entire row right by #N$01
. position.
  $67D4,$01 Skip the last column of the source row.
  $67D5,$01 Skip the last column of the destination row.
  $67D6,$02 Decrease the row counter by one and loop back to #R$6794 until all
. of the rows have been processed.
  $67D8,$03 Point #REGhl at the top of the left-hand column, #N$5800 (attribute
. buffer).
  $67DB,$03 Jump to #R$6700.

u $67DE

c $67E9 Draw Playarea
@ $67E9 label=DrawPlayarea
D $67E9 Moves the playarea attributes, once the pixels have scrolled by a whole
. column.
  $67E9,$07 Return if *#R$7814 is not equal to #N$02.
  $67F0,$02 Reset the scroll count to #N$00.
  $67F2,$01 Point #REGhl at #R$7815.
  $67F3,$01 Fetch the scroll direction total.
  $67F4,$02 Return if this is zero, as the scrolls cancelled each other out.
  $67F6,$02 Reset the scroll direction total to #N$00.
  $67F8,$05 Jump to #R$672E if both scrolls were to the left (#N$02).
  $67FD,$03 Jump to #R$678C.

c $6800 Redraw Playarea
@ $6800 label=RedrawPlayarea
D $6800 Draws the whole playarea by scrolling it into view.
R $6800 A Scroll phase
R $6800 HL Level position of the left-hand side of the playarea
  $6800,$03 Write the scroll phase to *#R$7819.
N $6803 The playarea is #N$08 terrain blocks wide, so start that far back.
  $6803,$04 Move left #N$08 blocks.
  $6807,$02 Jump to #R$680D if this is still in the same group of #N$05 rows.
  $6809,$04 Move up to the other group of #N$05 rows.
N $680D Set up the starting position.
@ $680D label=RedrawPlayarea_StorePointer
  $680D,$03 Write the position to *#R$7817.
  $6810,$06 Write #N($0000,$04,$04) to *#R$7814 and *#R$7815, so that no scrolls
. have been counted.
  $6816,$02 Set a counter in #REGb of #N$20 columns.
N $6818 Each scroll is half a column, so scroll twice for each one.
@ $6818 label=RedrawPlayarea_Loop
  $6818,$01 Stash the column counter on the stack.
  $6819,$03 Call #R$659C.
  $681C,$03 Call #R$659C.
  $681F,$03 Call #R$67E9.
  $6822,$01 Restore the column counter from the stack.
  $6823,$02 Decrease the column counter by one and loop back to #R$6818 until
. the whole playarea has been drawn.
  $6825,$01 Return.

u $6826

c $6828 Get Keyboard Input
@ $6828 label=KeyboardInput
D $6828 Reads the whole keyboard, using each half-row of keys for one direction.
. These are the standard controls.
R $6828 O:A The directions which are being pressed, see #R$7828 (bit 4 is for freeze)
N $6828 #REGe collects one bit for each half-row, and #REGd counts them. #REGd
. starts with seven bits set, and one of these is shifted out for each half-row.
. When a zero comes out instead, all eight have been read, and #REGd has become
. #N$00.
  $6828,$03 Set #REGd to #N$FE and #REGe to #N$00.
  $682B,$03 Start with the first half-row, port #N$FE.
N $682E Read one half-row of keys.
@ $682E label=KeyboardInput_ReadRowLoop
  $682E,$02 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$FE | SHIFT | Z | X | C | V }
. { #N$FD | A | S | D | F | G }
. { #N$FB | Q | W | E | R | T }
. { #N$F7 | 1 | 2 | 3 | 4 | 5 }
. { #N$EF | 0 | 9 | 8 | 7 | 6 }
. { #N$DF | P | O | I | U | Y }
. { #N$BF | ENTER | L | K | J | H }
. { #N$7F | SPACE | SYM SHIFT | M | N | B }
. TABLE#
  $6830,$01 Invert the bits, so that a pressed key is a one.
  $6831,$02,b$01 Keep only bits 0-4.
  $6833,$02 Jump to #R$6836 with the carry flag clear if none of these keys are
. being pressed.
  $6835,$01 Set the carry flag, as at least one key is being pressed.
N $6836 Add the result for this half-row.
@ $6836 label=KeyboardInput_StoreRow
  $6836,$02 Rotate the carry flag into bit 0 of #REGe.
  $6838,$02 Rotate the counter in #REGd.
  $683A,$02 Jump to #R$6840 if all of the half-rows have been read.
  $683C,$02 Rotate #REGb left, for the port of the next half-row.
  $683E,$02 Jump to #R$682E.
N $6840 #REGe now holds one bit for each half-row of keys. Convert these into
. the directions which are described at #R$7828.
@ $6840 label=KeyboardInput_Convert
  $6840,$01 Fetch the bits for the half-rows.
N $6841 "SPACE" to "B" are for right.
  $6841,$05 Set bit 0 of #REGd if any of these keys are being pressed.
N $6846 "ENTER" to "H" are for down.
@ $6846 label=KeyboardInput_TestEnterRow
  $6846,$05 Set bit 2 of #REGd if any of these keys are being pressed.
N $684B "P" to "Y" are for up.
@ $684B label=KeyboardInput_TestTopRightRow
  $684B,$05 Set bit 3 of #REGd if any of these keys are being pressed.
N $6850 "0" to "6" are for freeze.
@ $6850 label=KeyboardInput_TestHighNumbers
  $6850,$05 Set bit 4 of #REGd if any of these keys are being pressed.
N $6855 "1" to "5" are for freeze.
@ $6855 label=KeyboardInput_TestLowNumbers
  $6855,$05 Set bit 4 of #REGd if any of these keys are being pressed.
N $685A "Q" to "T" are for up.
@ $685A label=KeyboardInput_TestTopLeftRow
  $685A,$05 Set bit 3 of #REGd if any of these keys are being pressed.
N $685F "A" to "G" are for down.
@ $685F label=KeyboardInput_TestMiddleLeftRow
  $685F,$05 Set bit 2 of #REGd if any of these keys are being pressed.
N $6864 "CAPS SHIFT" to "V" are for left.
@ $6864 label=KeyboardInput_TestCapsShiftRow
  $6864,$05 Set bit 1 of #REGd if any of these keys are being pressed.
N $6869 If left and right are both being pressed, ignore them.
@ $6869 label=KeyboardInput_CancelLeftRight
  $6869,$01 Fetch the directions.
  $686A,$02,b$01 Keep only bits 0-1.
  $686C,$04 Jump to #R$6872 unless both of these bits are set.
  $6870,$02 Clear both of these bits in #REGd.
N $6872 If up and down are both being pressed, ignore them.
@ $6872 label=KeyboardInput_CancelUpDown
  $6872,$01 Fetch the directions.
  $6873,$02,b$01 Keep only bits 2-3.
  $6875,$04 Jump to #R$687B unless both of these bits are set.
  $6879,$02 Clear both of these bits in #REGd.
N $687B All of the keys have been checked.
@ $687B label=KeyboardInput_Return
  $687B,$01 Return the directions in #REGa.
  $687C,$01 Return.

u $687D

c $6880 Display Speedometer
@ $6880 label=DisplaySpeedometer
R $6880 A The speed value
R $6880 DE Points to #N$5A45 (attribute buffer), which is the speedometer
E $6880 Continue on to #R$6893.
  $6880,$04 Jump to #R$6885 if the player is moving right.
  $6884,$01 Flip the speed, so that a higher number is always faster.
N $6885 Strip off the direction bit.
@ $6885 label=ProcessSpeedValue
  $6885,$02,b$01 Keep only bits 0-6.
  $6887,$02 Divide the speed value by two and store the result in #REGl (scaled
. speed value).
  $6889,$02 Set the base offset value in #REGa of #N$A7.
  $688B,$04 No operation.
  $688F,$02 Update #REGl to #N$A7 - the scaled speed value.
  $6891,$02 Set #REGh to the high byte of the display data table.

c $6893 Copy #N$0C Bytes
@ $6893 label=CopyTwelveBytes
R $6893 HL Source address
R $6893 DE Destination address
  $6893,$18 Copy #N$0C bytes from the source address to the destination
. address.
  $68AB,$01 Return.

u $68AC

c $68AD Remove Sprites
@ $68AD label=RemoveSprites
  $68AD,$05 Return if *#R$781B is zero (no sprite blocks on the screen).
N $68B2 Whilst this routine is clearing sprites, the data is stored per
. character block, e.g. a kangaroo may span 3 character blocks - and data is
. stored individually for each of those three blocks, so the count is +3 for
. a kangaroo (when it is covering those three blocks).
  $68B2,$03 Point #REGhl at the end of the saved data, using *#R$781C.
  $68B5,$01 Set a counter in #REGb of the number of character blocks needed to
. clear all the sprites.
  $68B6,$02 Set a "clear" value (#N$00) in #REGc.
N $68B8 Each block has #N$07 bytes of saved data, which are read backwards: the
. attribute buffer address, the attribute, and then four pixel lines.
@ $68B8 label=RemoveSingleSpriteBlock_Loop
  $68B8,$04 Fetch the attribute buffer address of the block into #REGde.
  $68BC,$02 Fetch the background attribute.
  $68BE,$01 Write the background attribute back to the attribute buffer.
  $68BF,$01 Move to the last of the saved pixel lines.
N $68C0 Convert the attribute address to the screen buffer address of the bottom
. pixel line in the same block.
  $68C0,$03 Subtract #N$11 from the high byte.
  $68C3,$02,b$01 Set bits 0-2, for the bottom pixel line.
  $68C5,$01 Store the new high byte in #REGd.
  $68C6,$01 Swap the screen buffer address into #REGhl, and the saved data into
. #REGde.
N $68C7 The background only uses every other pixel line, so the lines in between
. just need to be cleared.
  $68C7,$16 Work up from the bottom of the block, clearing one pixel line and
. then restoring the next one from the saved data, for all #N$08 lines.
  $68DD,$01 Swap the saved data back into #REGhl.
  $68DE,$02 Decrease the sprite block counter by one and loop back to #R$68B8
. until all the sprite blocks have been reverted to backgrounds.
N $68E0 All sprite blocks are now reverted!
  $68E0,$03 Write the start of the saved data back to *#R$781C.
  $68E3,$04 Mark that no sprite blocks are now active at *#R$781B.
  $68E7,$01 Return.

u $68E8

c $68EC Complete Sprite Sequence
@ $68EC label=CompleteSpriteSequence
R $68EC B' Active block counter
R $68EC HL' Sprite background buffer pointer
  $68EC,$01 Switch to the shadow registers.
  $68ED,$03 Write the updated sprite background buffer pointer to *#R$781C.
  $68F0,$04 Write the updated active block counter to *#R$781B.
  $68F4,$01 Switch back to the normal registers.
  $68F5,$01 Return.

c $68F6 Draw Sprite
@ $68F6 label=DrawSprite
R $68F6 BC Sprite data pointer
R $68F6 HL Screen buffer address
R $68F6 HL' Sprite background buffer
  $68F6,$01 Read the current screen data (row #N$01).
  $68F7,$01 Switch to the shadow registers.
  $68F8,$01 Save row #N$01 background data to the sprite background buffer.
  $68F9,$01 Move to the next position in the background buffer.
  $68FA,$01 Switch back to the normal registers.
  $68FB,$02 Write sprite pixel data to row #N$01 of the screen buffer.
  $68FD,$01 Move to the next sprite data byte.
  $68FE,$01 Move to row #N$02 in the screen buffer.
  $68FF,$02 Write sprite pixel data to row #N$02 of the screen buffer.
  $6901,$01 Move to the next sprite data byte.
  $6902,$01 Move to row #N$03 in the screen buffer.
  $6903,$01 Read the current screen data (row #N$03).
  $6904,$01 Switch to the shadow registers.
  $6905,$01 Save row #N$03 background data to the sprite background buffer.
  $6906,$01 Move to the next position in the background buffer.
  $6907,$01 Switch back to the normal registers.
  $6908,$02 Write sprite pixel data to row #N$03 of the screen buffer.
  $690A,$01 Move to the next sprite data byte.
  $690B,$01 Move to row #N$04 in the screen buffer.
  $690C,$02 Write sprite pixel data to row #N$04 of the screen buffer.
  $690E,$01 Move to the next sprite data byte.
  $690F,$01 Return.

c $6910 Convert Screen Buffer Address To Attribute Buffer
@ $6910 label=ScreenBufferToAttributeBuffer
D $6910 This only works for the top two thirds of the screen, which is where the
. playarea is.
R $6910 HL Screen buffer address
E $6910 Continue on to #R$691B.
N $6910 The high byte needs to be #N$58 for the top third of the screen, or
. #N$59 for the middle third.
  $6910,$03 Set the carry flag if this is in the top third of the screen.
  $6913,$01 Set #REGa to #N$FF if the carry flag is set, or #N$00 if not.
  $6914,$02 Add #N$59.
  $6916,$01 Store the high byte, so that #REGhl points to the attribute buffer.
  $6917,$01 Fetch the attribute which is already there.
  $6918,$01 Stash the attribute buffer address on the stack.
  $6919,$01 Switch to the shadow registers.
  $691A,$01 Restore the attribute buffer address from the stack into #REGde'.

c $691B Colourise Sprite
@ $691B label=ColouriseSprite
D $691B Saves the attribute beneath a sprite block and then colours the block
. in.
R $691B A The attribute which is already there
R $691B B' Sprite block counter
R $691B C' Sprite attribute
R $691B DE' Attribute buffer address
R $691B HL' Background buffer store
R $691B HL Attribute buffer address
  $691B,$01 Add one to the sprite block counter.
  $691C,$02 Save the old attribute in #R$B200.
  $691E,$02 Save the low byte of the attribute buffer address.
  $6920,$02 Save the high byte of the attribute buffer address.
N $6922 The terrain is never #COLOUR$07 but the player is, so if this is what
. was already here then the player is beneath this sprite.
  $6922,$02 Compare the old attribute with #COLOUR$07.
  $6924,$01 Fetch the sprite attribute.
  $6925,$01 Switch back to the normal registers.
  $6926,$01 Write the sprite attribute to the attribute buffer.
  $6927,$01 Return if the player isn't here.
  $6928,$03 Jump to #R$73F2.

u $692B
C $692B,$01

c $692C Draw Sprite Object
@ $692C label=DrawSpriteObject
D $692C Draws a sprite from its ID, saving the background beneath it so that
. #R$68AD can put it back later.
R $692C A Sprite frame ID
R $692C C Sprite colour
R $692C D Sprite row
R $692C E Sprite column
R $692C O:C' Sprite colour
  $692C,$01 Keep the sprite frame ID in #REGb.
  $692D,$01 Fetch the sprite colour.
  $692E,$01 Switch to the shadow registers.
  $692F,$03 Point #REGhl' at the next free space for saving the background,
. using *#R$781C.
  $6932,$01 Keep the sprite colour in #REGc'.
  $6933,$04 Fetch the count of active sprite blocks from *#R$781B into #REGb'.
  $6937,$01 Switch back to the normal registers.
N $6938 Find the entry for this sprite in #R$BE00.
  $6938,$03 Set #REGl to the frame ID * #N$02.
N $693B This is quite clever, and very subtle. It's probably easier here to
. show examples:
. #TABLE(default,centre,centre)
. { =h Input Value | =h Output in #REGhl }
. #FOREACH($0D,$12,$87,$C7)(n,{ #Nn | #SIM(start=$692C,stop=$693F,a=n)#R({sim[HL]})(#N({sim[HL]})) })
. TABLE#
. From a quick glance, the following code looks pretty straight-forward, just a
. little strange: #REGh=(frame ID * #N$02) + #N$BE - (frame ID * #N$02).
.
. #HTML(The cleverness here is with the carry flag and the <code>ADC</code>
. instruction.)
.
. #HTML(When the multiplication of the frame ID passes #N($100), the carry flag
. is set and this is included when adding the graphics high byte #N$BE. The
. <code>SUB #REGl</code> then removes the "frame ID * #N$02" part, leaving just
. #N$BE + carry flag.)
  $693B,$04 Load #REGh with the high byte for the graphics data: #N$BE + the
. carry flag.
  $693F,$01 Load the original frame ID into #REGa.
N $6940 Fetch the sprite data.
  $6940,$03 Fetch the sprite data address from *#REGhl and store it in #REGbc.
N $6943 Setting bit 5 of the sprite ID draws the sprite half a row higher.
  $6943,$05 Jump to #R$6DA8 if bit 5 of the sprite ID is set.
N $6948 The sprite is made of columns of character blocks. Each column starts
. with its offset from the last block drawn.
  $6948,$01 Fetch the column offset.
N $6949 Move to the start of this column.
@ $6949 label=ProcessNextFrame
  $6949,$01 Move to the row offset.
  $694A,$02 Add the column offset to the screen column.
  $694C,$01 Fetch the row offset.
  $694D,$01 Move to the pixel data.
N $694E Blocks after the first one in a column join here, with a row offset of
. #N$01.
@ $694E label=CalculatePosition
  $694E,$02 Add the row offset to the screen row.
N $6950 Check if this block is on the screen.
  $6950,$04 Jump to #R$6959 if the row is #N$10 or higher.
  $6954,$05 Jump to #R$696E if the column is lower than #N$20.
N $6959 The block is off the screen, so skip it.
@ $6959 label=SkipToNextFrame
  $6959,$06 Move past the #N($0008,$04,$04) bytes of pixel data for this block.
N $695F Check for the end of the column (#N$FF).
@ $695F label=CheckNextFrame
  $695F,$02 Set the zero flag if this is the end of the column.
  $6961,$02 Set the row offset to #N($01), for the block directly below.
  $6963,$02 Jump back to #R$694E if there's another block in this column.
N $6965 The column is finished, so check for the end of the sprite (#N$80).
  $6965,$01 Move past the end of the column.
  $6966,$01 Fetch the next byte, which is either the end of the sprite or the
. next column offset.
  $6967,$04 Jump back to #R$6949 if this isn't the end of the sprite.
  $696B,$03 Jump to #R$68EC.
N $696E The block is on the screen, so draw it. First, convert the row and
. column into a screen buffer address.
@ $696E label=DrawVisibleFrame
  $696E,$03 Add the row to the high byte of the screen buffer.
  $6971,$02,b$01 Keep only bits 3 and 6, which select the third of the screen.
  $6973,$01 Store the high byte of the address in #REGh.
  $6974,$04 Fetch the row again, and multiply it by #N$20.
  $6978,$02,b$01 Keep only bits 5-7, which are the row within this third of the
. screen.
  $697A,$02 Add the column, and store the low byte of the address in #REGl.
N $697C Draw all #N$08 pixel lines of the block, and then colour it in.
  $697C,$03 Call #R$68F6 to draw the top half of the block.
  $697F,$01 Move down to the next pixel line.
  $6980,$03 Call #R$68F6 to draw the bottom half of the block.
  $6983,$03 Call #R$6910.
  $6986,$02 Jump back to #R$695F.

u $6988
C $6988,$03 Write #REGa to *#R$7825.
C $698B,$01 Switch to the shadow registers.
C $698C,$01 Write #REGa to *#REGhl.
C $698D,$01 Load the active sprite block count into #REGh.
C $698E,$01 Load the attribute byte into #REGl.
C $698F,$03 Jump to #R$691B.

u $6992

c $6996 Get Terrain Section
@ $6996 label=GetTerrainSection
D $6996 Finds the section of terrain which follows on from the current one. The
. player's input chooses between the routes, where there's more than one.
R $6996 A Offset of the first of the three routes
R $6996 HL Level position
R $6996 O:HL Terrain section pointer
  $6996,$01 Store the offset of the routes in #REGe.
  $6997,$03 Fetch *#R$7828.
N $699A Each group of three routes is in the order: down, straight on and up.
. #R$709D also calls this part with a random number, to choose a route for an
. object.
@ $699A label=GetTerrainSection_TestInput
  $699A,$04 Jump to #R$69A4 with the first route if "down" is being pressed.
  $699E,$01 Move to the "straight on" route.
  $699F,$04 Jump to #R$69A4 if "up" isn't being pressed.
  $69A3,$01 Move to the "up" route.
N $69A4 Look up the route for this terrain block. Each block has #N$12 bytes in
. #R$B500.
@ $69A4 label=GetTerrainSection_LookUp
  $69A4,$03 Fetch the terrain block at this level position, and store it in
. #REGhl.
  $69A7,$02 Complete the address of the route in #REGde, by setting the high
. byte for #R$B500.
  $69A9,$01 Multiply the terrain block by #N$02.
  $69AA,$02 Store this in #REGbc.
  $69AC,$03 Multiply it by another #N($08), to make #N$10 times the terrain
. block.
  $69AF,$01 Add the #N$02 times from #REGbc, to make #N$12 times the terrain
. block.
  $69B0,$01 Add the address of the route.
  $69B1,$01 Fetch the number of the terrain section.
N $69B2 Convert the terrain section number in #REGa to a pointer.
@ $69B2 label=GetTerrainSection_SetPointer
  $69B2,$02 Multiply this by #N($04), as each terrain section uses #N$04 bytes.
  $69B4,$03 Point #REGhl at this terrain section in #R$BB00.
  $69B7,$01 Return.

u $69B8

u $69BA
C $69BA,$01 Multiply #REGhl by #N$02.
C $69BB,$01 Add #REGbc to this.
C $69BC,$01 Return.

u $69BD

c $69BE Get Vertical Movement
@ $69BE label=GetVerticalMovement
D $69BE Returns whether leaving this terrain section moves up a row (#N$FF),
. down a row (#N$01), or stays on the same row (#N$00).
R $69BE HL Terrain section pointer
R $69BE O:A Vertical movement
  $69BE,$04 Move to the third byte of the terrain section.
  $69C2,$01 Fetch the third byte.
  $69C3,$01 Rotate the "up" bit (bit 7) into the carry flag.
  $69C4,$01 Set #REGa to #N$FF if the "up" bit was set, or #N$00 if not.
  $69C5,$01 Return if this section moves up a row.
  $69C6,$03 Return if this section stays on the same row (the "down" bit, bit 6,
. isn't set).
  $69C9,$01 Set #REGa to #N($01), to move down a row.
  $69CA,$01 Return.
N $69CB Moves the player on to the next part of the level. #REGbc is
. #N($0001,$04,$04) when moving right, or #N$FFFF when moving left.
@ $69CB label=MoveToNextTerrain
  $69CB,$03 Call #R$69BE.
  $69CE,$01 Store the vertical movement in #REGe.
  $69CF,$03 Fetch the player's level position from *#R$782E.
  $69D2,$02 Move up or down a row, if needed.
  $69D4,$01 Move one column left or right.
  $69D5,$03 Jump to #R$69DD if the player is still in the same group of #N$05
. rows.
N $69D8 The player has gone past the side of the level buffer, which has already
. moved #REGh by one row. Move it another #N($04), to the same row in the other
. group of #N$05 rows.
  $69D8,$03 Multiply the direction by #N$04.
  $69DB,$02 Add this to the row.
N $69DD Pick the routes, using the direction and the vertical movement.
@ $69DD label=MoveToNextTerrain_LookUp
  $69DD,$01 Fetch the high byte of the direction (#N$00 for right or #N$FF for
. left).
  $69DE,$02,b$01 Keep only bits 0-1.
  $69E0,$01 Add one, which gives #N$01 for right or #N$04 for left.
  $69E1,$02 Add the vertical movement, and keep a copy in #REGe.
  $69E3,$03 Call #R$6F62.
  $69E6,$02 Multiply this by #N($03), as there are three routes for each.
  $69E8,$03 Call #R$6996.
  $69EB,$03 Write the new terrain section to *#R$7831.
  $69EE,$03 Fetch *#R$7830 for the calling routine.
  $69F1,$01 Return.

u $69F2

c $6A00 Move Player Right
@ $6A00 label=MovePlayerRight
D $6A00 Moves the player one step to the right through the terrain. #R$6AAC does
. the same for moving left.
  $6A00,$04 Increase the position within the terrain section (*#R$7830) by one.
  $6A04,$02,b$01 Keep only bits 0-2.
  $6A06,$03 Write the new position back to *#R$7830.
  $6A09,$03 Fetch the terrain section pointer from *#R$7831.
  $6A0C,$03 Set #REGbc to #N($0001,$04,$04), to move forwards through the level.
  $6A0F,$03 Call #R$69CB if the player has moved on to the next section.
  $6A12,$02 Each position uses two bytes, so store the position * #N$02 in
. #REGc.
  $6A14,$02 Jump to #R$6A27.

u $6A16

c $6A17 Add Speed To Pointer
@ $6A17 label=AddSpeedToPointer
D $6A17 Only reached from #R$6AC5, which nothing jumps to.
E $6A17 Continue on to #R$6A27.
  $6A17,$02,b$01 Keep only bits 0-6.
  $6A19,$05 Subtract #N($02), without going below #N$00.
@ $6A1E label=AddSpeedToPointer_Add
  $6A1E,$04 Divide this by #N$04.
  $6A22,$05 Add the result to #REGhl.

c $6A27 Update Player Position
@ $6A27 label=UpdatePlayerPosition
D $6A27 Looks up what happens at this point in the terrain, then moves the
. player up or down, changes their speed, and runs any action.
N $6A27 Each terrain section uses one of the #N$10 byte records at #R$C000,
. which has a sprite ID and a movement byte for each of the #N$08 positions
. along it.
. #TABLE(default,centre,centre)
. { =h Bits | =h Movement Byte }
. { 0 | Fixed speed }
. { 1 | Set if bits 2-3 are used }
. { 2-3 | Move up, move down, reduce the speed value or increase it }
. { 4 | Set if there's an action }
. { 5-7 | The action number }
. TABLE#
  $6A27,$01 Fetch the record number for this terrain section.
  $6A28,$04 Swap the two halves of the record number around.
  $6A2C,$01 Keep a copy of this in #REGl.
  $6A2D,$02,b$01 Keep only bits 0-3, which are the high byte of the record's
. offset.
  $6A2F,$03 Add this to the high byte of #R$C000, and store it in #REGh.
  $6A32,$01 Fetch the copy of the swapped record number.
  $6A33,$02,b$01 Keep only bits 4-7, which are the low byte of the record's
. offset.
  $6A35,$01 Add the offset for the player's position in this section.
  $6A36,$01 Complete the address in #REGhl.
  $6A37,$01 Fetch the sprite ID.
  $6A38,$01 Move to the movement byte.
  $6A39,$03 Write the sprite ID to *#R$7834.
  $6A3C,$01 Fetch the movement byte.
N $6A3D Bit 0 of the movement byte is copied to the fixed speed flag.
  $6A3D,$05 Write #N$00 to *#R$7826.
  $6A42,$01 Rotate the fixed speed bit into the carry flag.
  $6A43,$02 Jump to #R$6A46 if the speed isn't fixed here.
  $6A45,$01 Set the fixed speed flag.
N $6A46 Check if the terrain moves the player, or changes their speed.
@ $6A46 label=UpdatePlayerPosition_TestVertical
  $6A46,$01 Rotate bit 1 of the movement byte into the carry flag.
  $6A47,$01 Keep the rest of the movement byte in #REGc for later.
  $6A48,$02 Jump to #R$6A6D if the terrain doesn't move the player or change
. their speed.
  $6A4A,$02,b$01 Keep only bits 0-1, which were bits 2-3 of the movement byte.
  $6A4C,$02 Point #REGhl at #R$7833.
  $6A4E,$02 Jump to #R$6A51 if this isn't #N$00 (move up).
  $6A50,$01 Move the player up one row.
N $6A51 Check for moving down.
@ $6A51 label=UpdatePlayerPosition_TestDown
  $6A51,$01 Decrease the movement by one.
  $6A52,$02 Jump to #R$6A55 if this wasn't #N$01 (move down).
  $6A54,$01 Move the player down one row.
N $6A55 The other two movements change the speed. This is the current speed if
. the speed is fixed here, or the speed set by the controls if not.
@ $6A55 label=UpdatePlayerPosition_SelectSpeed
  $6A55,$02 Point #REGhl at #R$7826.
  $6A57,$01 Store the movement in #REGb.
  $6A58,$04 Subtract the fixed speed flag from #N($23), to pick either #R$7822
. or #R$7823.
  $6A5C,$01 Fetch the speed.
  $6A5D,$01 Decrease the movement by one.
  $6A5E,$02 Jump to #R$6A65 if this wasn't #N$02 (reduce the speed value).
  $6A60,$04 Jump to #R$6A65 if this is already the fastest speed for moving left
. (#N$69).
  $6A64,$01 Reduce the speed value by one. This is faster when moving left, and
. slower when moving right.
N $6A65 Check for increasing the speed value.
@ $6A65 label=UpdatePlayerPosition_TestIncrease
  $6A65,$01 Decrease the movement by one.
  $6A66,$02 Jump to #R$6A6D if this wasn't #N$03 (increase the speed value).
  $6A68,$04 Jump to #R$6A6D if this is already the fastest speed for moving
. right (#N$96).
  $6A6C,$01 Increase the speed value by one. This is faster when moving right,
. and slower when moving left.
N $6A6D Lift the front wheel if the player is speeding up. The more the speed
. has changed, the higher the wheelie.
@ $6A6D label=UpdatePlayerPosition_TestWheelie
  $6A6D,$02 Point #REGhl at #R$7826.
  $6A6F,$04 Jump to #R$6A94 if the speed is fixed here.
  $6A73,$02 Point #REGhl at #R$7822.
  $6A75,$05 Jump to #R$6A7B if the player is moving right (bit 7 of *#REGhl is
. set).
  $6A7A,$01 The player is moving left, so invert the speed so that higher is
. always faster.
N $6A7B Do the same with the last speed, so that the two can be compared.
@ $6A7B label=UpdatePlayerPosition_FetchLastSpeed
  $6A7B,$01 Store the speed in #REGb.
  $6A7C,$01 Point #REGhl at #R$7821.
  $6A7D,$05 Jump to #R$6A83 if the last speed was for moving right (bit 7 of
. *#REGhl is set).
  $6A82,$01 Invert the last speed, as above.
N $6A83 Compare the last speed with the current speed.
@ $6A83 label=UpdatePlayerPosition_CompareSpeeds
  $6A83,$01 Subtract the current speed from the last speed.
  $6A84,$02 Jump to #R$6A94 if the player isn't speeding up.
  $6A86,$01 Invert the result, to give one less than the increase in speed.
  $6A87,$04 Divide this by #N($04), for the height of the wheelie.
  $6A8B,$02 Point #REGhl at #R$7834.
  $6A8D,$01 Add the sprite ID to the height of the wheelie.
  $6A8E,$04 Jump to #R$6A93 if this is still one of the wheelie sprites (bit 4
. isn't set).
  $6A92,$01 This is one too many, so go back to the previous sprite.
N $6A93 Use the wheelie sprite for the player.
@ $6A93 label=UpdatePlayerPosition_StoreSprite
  $6A93,$01 Write the new sprite ID to *#R$7834.
N $6A94 Check if anything else happens at this position.
@ $6A94 label=UpdatePlayerPosition_TestAction
  $6A94,$01 Fetch the rest of the movement byte.
  $6A95,$03 Rotate the "action" bit into the carry flag.
  $6A98,$01 Return if there's no action here.
N $6A99 There are #N$07 actions. They are contained in a jump table at: #R$B4DC
. onwards.
  $6A99,$02,b$01 Keep only bits 0-2, which are the action number.
  $6A9B,$06 Point #REGhl at the entry for this action in #R$B4DC. Each one is
. #N$02 bytes.
N $6AA1 Fetch the related action from the jump table and jump to it.
  $6AA1,$04 Fetch the address of the action.
  $6AA5,$01 Jump to *#REGhl.

u $6AA6

c $6AAC Move Player Left
@ $6AAC label=MovePlayerLeft
  $6AAC,$04 Decrease the position within the terrain section (*#R$7830) by one.
  $6AB0,$02,b$01 Keep only bits 0-2.
  $6AB2,$03 Write the new position back to *#R$7830.
  $6AB5,$03 Set #REGbc to #N$FFFF (minus one), to move back through the level.
  $6AB8,$03 Fetch the terrain section pointer from *#R$7831.
  $6ABB,$05 Call #R$69CB if the player has moved on to the next section.
  $6AC0,$02 Each position uses two bytes, so store the position * #N$02 in
. #REGc.
  $6AC2,$03 Jump to #R$6A27.
N $6AC5 Unused. Nothing jumps here.
@ $6AC5 label=MovePlayerLeft_AddSpeed
  $6AC5,$01 Invert the bits in #REGa.
  $6AC6,$03 Jump to #R$6A17.
N $6AC9 The player has slowed down enough to turn around, and is now facing
. left.
@ $6AC9 label=TurnAround_Left
  $6AC9,$06 No operation.
  $6ACF,$03 Call #R$68AD.
  $6AD2,$02 Scroll the playarea #N$0A times.
@ $6AD4 label=TurnAround_LeftLoop
  $6AD4,$01 Stash the scroll counter on the stack.
  $6AD5,$03 Call #R$6650.
  $6AD8,$03 Call #R$67E9.
  $6ADB,$03 Loop back to #R$6AD4 until the scrolling is done.
  $6ADE,$02 Set #REGa to the slowest speed for moving left (#N$7F).
N $6AE0 Both directions meet here to set the new speed.
@ $6AE0 label=TurnAround_SetSpeed
  $6AE0,$08 Write the new speed to #R$7821, #R$7822 and #R$7823.
  $6AE8,$03 Write #N$00 to *#R$7824.
  $6AEB,$04 Write #N$01 to *#R$781A.
  $6AEF,$08 Fetch the third byte of the current terrain section, which holds the
. section for the opposite direction.
  $6AF7,$02,b$01 Keep only bits 0-5.
  $6AF9,$06 Convert this into a pointer using #R$69B2, and write it to *#R$7831.
  $6AFF,$04 Reset the stack pointer to #N$FFFF.
  $6B03,$03 Call #R$6D49. This never returns, as it jumps to the game loop on
. the next frame.
N $6B06 Unused.
  $6B06,$0A No operation.
N $6B10 The player has turned around, and is now facing right.
@ $6B10 label=TurnAround_Right
  $6B10,$06 No operation.
  $6B16,$03 Call #R$68AD.
  $6B19,$02 Scroll the playarea #N$0A times.
@ $6B1B label=TurnAround_RightLoop
  $6B1B,$01 Stash the scroll counter on the stack.
  $6B1C,$03 Call #R$659C.
  $6B1F,$03 Call #R$67E9.
  $6B22,$03 Loop back to #R$6B1B until the scrolling is done.
  $6B25,$02 Set #REGa to the slowest speed for moving right (#N$80).
  $6B27,$03 Jump to #R$6AE0.

u $6B2A

c $6B2D Handler: Player Sprite
@ $6B2D label=Handler_PlayerSprite
  $6B2D,$03 Fetch the speed from *#R$7822.
  $6B30,$02 Set the sprite offset in #REGe (#N$0D bytes).
  $6B32,$02 Check the direction bit.
  $6B34,$02 Jump to #R$6B38 if the player is moving forwards.
  $6B36,$02 Set an alternate sprite offset for the left-facing sprite (#N$12
. bytes).
N $6B38 Draw the player's sprite.
@ $6B38 label=SetPlayerSpriteDirection
  $6B38,$02 Set #INK$07 to #REGc.
  $6B3A,$04 Fetch #R$7833 in #REGd.
  $6B3E,$02 Fetch #R$7834 in #REGa.
  $6B40,$03 Call #R$692C.
  $6B43,$01 Return.

u $6B44
C $6B44,$01 Increment #REGd by one.
C $6B45,$01 Write #REGe to *#REGhl.
C $6B46,$01 Return.

u $6B47

c $6B48 Get Controls
@ $6B48 label=GetControls
D $6B48 Reads the player's input, using whichever control method is in use.
  $6B48,$03 Fetch the address of the control method from *#R$782C.
  $6B4B,$01 Jump to the control method.

c $6B4C Handler: Player Movement
@ $6B4C label=Handler_PlayerMovement
D $6B4C Lights the up and down arrows on the panel, changes the player's speed
. using the controls, and updates the gauges.
R $6B4C A Input state
  $6B4C,$03 Store the current player input state in *#R$7828.
N $6B4F Set up the directional indicator colours based on the input combination.
. The indicators show which direction the player will move on slopes.
N $6B4F Note that the middle body section is shared between the "UP" and "DOWN"
. arrows, this is why the logic controls three colour variables.
  $6B4F,$02 Initialise the "UP" indicator colour in #REGc to #INK$00 (OFF).
  $6B51,$03 Set #INK$06 (ON) for both #REGd (the middle body section of the
. indicators) and #REGe (the "DOWN" indicator).
  $6B54,$04 Jump to #R$6B61 if "DOWN" is being pressed.
N $6B58 A "DOWN" key is not being pressed, so activate the "UP" indicator.
  $6B58,$01 Change the "UP" indicator colour in #REGc to #INK$06 (ON).
  $6B59,$02 Clear the "DOWN" indicator colour in #REGe to #INK$00 (OFF).
  $6B5B,$04 Jump to #R$6B61 if "UP" is being pressed.
N $6B5F Neither "UP" nor "DOWN" is being pressed, so clear both indicators.
  $6B5F,$01 Clear the "UP" indicator colour in #REGc to #INK$00 (OFF).
  $6B60,$01 Clear the middle body section colour in #REGd to #INK$00 (OFF).
N $6B61 Paint the indicators.
N $6B61 First paint the "UP" section.
@ $6B61 label=UpdateIndicatorDisplay
  $6B61,$03 Point #REGhl at the top of the indicators, #N$5A53 (attribute
. buffer), to paint the "UP" section.
  $6B64,$03 Write #REGc containing the "UP" indicator colour value to the
. top left and right of the "UP" indicator.
N $6B67 The body of the indicator is shared between both "UP" and "DOWN"
. indicator arrows.
  $6B67,$02 Alter the attribute buffer location to point to the body of the
. indicator.
  $6B69,$03 Write #REGd containing the middle section of the indicator colour
. value to the middle left and right of the indicator body.
N $6B6C Finally, paint the "DOWN" section.
  $6B6C,$02 Alter the attribute buffer location to point to the bottom of the
. indicators to paint the "DOWN" section.
  $6B6E,$03 Write #REGe containing the "DOWN" indicator colour value to the
. bottom left and right of the "DOWN" indicator.
  $6B71,$03 No operation.
N $6B74 Change the speed which the player is asking for. Right makes it higher
. and left makes it lower.
  $6B74,$03 Point #REGhl at the speed set by the controls (*#R$7823).
  $6B77,$02,b$01 Keep only bits 0-1.
  $6B79,$02 Jump to #R$6B99 if neither left nor right is being pressed.
  $6B7B,$01 Rotate bit 0 (right) into the carry flag.
  $6B7C,$01 Fetch the speed set by the controls.
  $6B7D,$02 Jump to #R$6B8C if left is being pressed.
N $6B7F Right is being pressed.
  $6B7F,$06 Jump to #R$6B99 with #N$00 (not braking) in #REGa if this is already
. the top speed for moving right (#N$96).
  $6B85,$01 Move the speed one step to the right.
  $6B86,$04 Jump to #R$6B99 if this speed is for moving right, as the player
. isn't braking.
  $6B8A,$02 Jump to #R$6B97, as pressing right while moving left is braking.
N $6B8C Left is being pressed.
@ $6B8C label=PlayerMovement_Left
  $6B8C,$06 Jump to #R$6B99 with #N$00 (not braking) in #REGa if this is already
. the top speed for moving left (#N$69).
  $6B92,$01 Move the speed one step to the left.
  $6B93,$04 Jump to #R$6B99 if this speed is for moving left, as the player
. isn't braking.
N $6B97 The player is pressing the opposite way to the way they're moving.
@ $6B97 label=PlayerMovement_Braking
  $6B97,$02 Set #REGa to #N$02 (braking).
N $6B99 #REGa is #N$02 if the player is braking, or #N$00 if not.
@ $6B99 label=PlayerMovement_StoreBraking
  $6B99,$03 Write #REGa to *#R$7829.
N $6B9C Count down the delay which is used further down, at #R$6BC3.
  $6B9C,$02 Point #REGhl at #R$7827.
  $6B9E,$04 Jump to #R$6BA3 if the delay has already finished.
  $6BA2,$01 Take one off the delay.
N $6BA3 Move the actual speed one step closer to the speed set by the controls.
@ $6BA3 label=PlayerMovement_UpdateSpeed
  $6BA3,$01 Point #REGhl at #R$7826.
  $6BA4,$04 Jump to #R$6BC3 if the terrain is controlling the speed.
  $6BA8,$03 Fetch the speed set by the controls from *#R$7823.
  $6BAB,$04 Jump to #R$6BC3 if *#R$7822 already matches it.
  $6BAF,$01 Keep a copy of the current speed in #REGa.
  $6BB0,$02 Jump to #R$6BB4 if the speed set by the controls is lower than the
. current speed.
  $6BB2,$02 Add #N$02 to the speed. The next instruction takes #N$01 off again,
. so this is one step up overall.
N $6BB4 Check if this step has turned the player around.
@ $6BB4 label=PlayerMovement_ReduceSpeed
  $6BB4,$01 Take #N$01 off the speed.
  $6BB5,$04 Jump to #R$6BC3 unless the speed has just moved between #N$7F (left)
. and #N$80 (right). Within the range of speeds which the player can reach, no
. other step makes #N$FF when the old and new speeds are merged.
N $6BB9 The player is now facing the other way.
  $6BB9,$03 Write the new speed to *#R$7821 too.
  $6BBC,$04 Jump to #R$6AC9 if the player is now moving left.
  $6BC0,$03 Jump to #R$6B10, as the player is now moving right.
N $6BC3 Not turning around, so bring *#R$7821 one step closer to the current
. speed. This happens on every frame when slowing down, but has to wait for the
. delay in *#R$7827 when speeding up.
@ $6BC3 label=PlayerMovement_FollowSpeed
  $6BC3,$07 Jump to #R$6BEB if *#R$7822 and *#R$7821 are the same.
  $6BCA,$02 Jump to #R$6BD9 if the current speed is lower than the last speed.
  $6BCC,$01 Move the last speed one step up.
  $6BCD,$03 Jump to #R$6BEA if the player is moving left, as a higher number
. means that they're slowing down.
  $6BD0,$06 Jump to #R$6BE5 if *#R$7827 is zero, to keep this step and start the
. delay again.
  $6BD6,$01 The delay hasn't finished, so undo the step.
  $6BD7,$02 Jump to #R$6BEA.
N $6BD9 The speed is lower than the last speed.
@ $6BD9 label=PlayerMovement_FollowLowerSpeed
  $6BD9,$01 Move the last speed one step down.
  $6BDA,$03 Jump to #R$6BEA if the player is moving right, as a lower number
. means that they're slowing down.
  $6BDD,$01 The player is speeding up to the left, so undo the step until the
. delay has been checked.
  $6BDE,$06 Jump to #R$6BEA if *#R$7827 is not zero.
  $6BE4,$01 The delay has finished, so move the last speed one step down after
. all.
N $6BE5 The player has sped up by one step, so start the delay again.
@ $6BE5 label=PlayerMovement_StartDelay
  $6BE5,$05 Write #N$03 to *#R$7827.
N $6BEA All of the speeds are up to date.
@ $6BEA label=PlayerMovement_Finish
  $6BEA,$01 No operation.
N $6BEB Update the gauges on the panel.
@ $6BEB label=PlayerMovement_UpdateGauges
  $6BEB,$03 Fetch the current speed from *#R$7822.
  $6BEE,$03 Point #REGde at the speedometer, #N$5A45 (attribute buffer).
  $6BF1,$03 Call #R$6880.
  $6BF4,$03 Fetch the speed set by the controls from *#R$7823.
  $6BF7,$02 Point #REGde at the rev counter, #N$5A85 (attribute buffer).
  $6BF9,$03 Jump to #R$6D28.

u $6BFC

c $6C00 Game Loop
@ $6C00 label=Game_Loop
D $6C00 Runs once for each frame. When the playarea is due to move it updates
. everything, and on the frames in between it only handles the controls and the
. objects.
M $6C00,$08 Flip bit 0 of *#R$782B.
  $6C00,$03 Fetch *#R$782B.
  $6C03,$02,b$01 Flip bit 0.
  $6C05,$03 Write it back to *#R$782B.
N $6C08 The game loop is often jumped to from the middle of other routines, so
. throw away anything they left on the stack.
  $6C08,$04 Set #REGsp to #N$FFFF.
N $6C0C Work out when the next frame starts, and count down to the next time the
. playarea moves.
  $6C0C,$04 Set #REGa to the value which *#SKOOLKID$5C78(FRAMES) will have when
. the next frame starts.
  $6C10,$04 Decrease *#R$781A by one.
  $6C14,$03 Write the next frame to *#R$785A.
  $6C17,$02 Jump to #R$6C73 if the playarea isn't due to move yet.
N $6C19 Moving the playarea takes longer than one frame, so allow two frames for
. it.
  $6C19,$01 Add one to *#R$785A.
  $6C1A,$02 Point #REGhl at #R$782B.
M $6C1C,$04 Flip bit 0 of *#R$782B again, to account for the extra frame.
  $6C1C,$01 Fetch the alternate frame flag.
  $6C1D,$02,b$01 Flip bit 0 again, to account for the extra frame.
  $6C1F,$01 Write it back to *#R$782B.
  $6C20,$02 No operation.
  $6C22,$05 Write #N$02 to *#R$7824, as the sprites are drawn along with the
. playarea.
  $6C27,$07 Jump to #R$6E18 if *#R$782A is not zero (the player has crashed).
N $6C2E Move the playarea, in the opposite direction to the player.
  $6C2E,$03 Call #R$68AD.
  $6C31,$07 Jump to #R$6C43 if the player is moving left.
  $6C38,$03 Call #R$659C.
  $6C3B,$03 Call #R$67E9.
  $6C3E,$03 Call #R$6A00.
  $6C41,$02 Jump to #R$6C4C.
N $6C43 The player is moving left.
@ $6C43 label=Game_Loop_MoveLeft
  $6C43,$03 Call #R$6650.
  $6C46,$03 Call #R$67E9.
  $6C49,$03 Call #R$6AAC.
N $6C4C The playarea has moved, so now update everything on it.
@ $6C4C label=Game_Loop_Update
  $6C4C,$03 Call #R$72C3.
  $6C4F,$03 Call #R$7311.
  $6C52,$03 Call #R$6B48.
  $6C55,$03 Call #R$6B4C.
N $6C58 Work out when to move the playarea next. The faster the player is
. moving, the shorter the delay.
  $6C58,$08 Fetch the speed from *#R$7822, and flip it if the player is moving
. right, so that a lower number is always faster.
N $6C60 A lower number is now always faster.
@ $6C60 label=Game_Loop_CalculateDelay
  $6C60,$05 Subtract #N($66), without going below #N$00.
N $6C65 Convert the speed into a number of frames.
@ $6C65 label=Game_Loop_StoreDelay
  $6C65,$08 Divide this by #N($04), add one, and write it to *#R$781A. This is
. the number of frames to wait before the playarea moves again.
  $6C6D,$03 No operation.
  $6C70,$03 Call #R$763C. This never returns, as it jumps to the game loop on
. the next frame.
N $6C73 The playarea isn't moving on this frame.
@ $6C73 label=Game_Loop_BetweenMoves
  $6C73,$06 Jump to #R$6C8F if *#R$782B is not zero, which is on every other
. frame.
  $6C79,$06 Jump to #R$6C88 if *#R$782A is not zero (the player has crashed).
  $6C7F,$03 Call #R$72C3.
  $6C82,$03 Call #R$6B48.
  $6C85,$03 Call #R$6B4C.
N $6C88 Everything has been updated, so draw it on the next frame.
@ $6C88 label=Game_Loop_RequestDraw
  $6C88,$04 Write #N$00 to *#R$7824, so that the sprites are drawn on the next
. frame.
  $6C8C,$03 Call #R$6D50. This never returns, as it jumps to the game loop on
. the next frame.
N $6C8F This is the frame after an update, so draw the sprites in their new
. positions.
@ $6C8F label=Game_Loop_DrawSprites
  $6C8F,$06 Jump to #R$6C9B if *#R$7824 is not zero.
  $6C95,$03 Call #R$68AD.
  $6C98,$03 Call #R$7311.
N $6C9B This frame is done.
@ $6C9B label=Game_Loop_WaitForFrame
  $6C9B,$03 Call #R$6D50. This never returns, as it jumps to the game loop on
. the next frame.
N $6C9E Unused. Nothing gets here, as the call above never returns.
  $6C9E,$01 Wait for the next frame.
  $6C9F,$0B No operation.

c $6CAA Game Initialisation
@ $6CAA label=GameInitialisation
D $6CAA Resets everything for a new game, builds the level, and draws the
. playarea.
  $6CAA,$03 Call #R$75AA.
N $6CAD Reset the game states.
@ $6CAD label=SetNewGameStates
  $6CAD,$06 Write #N$3400 to *#R$783C, which is a full tank.
  $6CB3,$05 Write #N$00 to *#R$7815.
  $6CB8,$03 Write #N$00 to *#R$7814.
  $6CBB,$04 Write #N$01 to *#R$781A.
  $6CBF,$03 Write #N$00 to *#R$781B.
  $6CC2,$06 Write #R$B200 to *#R$781C.
  $6CC8,$02 Point #REGhl at #R$7821.
N $6CCA Write #N$80 to #FOR$00,$02,,$01(n,#R($7821+n), , and ). This is the
. slowest speed, facing right.
  $6CCA,$02 Set a counter in #REGb for #N$03 speeds.
@ $6CCC label=GameInitialisation_SpeedLoop
  $6CCC,$02 Set this speed to #N$80.
  $6CCE,$01 Move on to the next speed.
  $6CCF,$02 Decrease the counter by one and loop back to #R$6CCC until all of
. the speeds are set.
N $6CD1 Write #N$00 to #FOR$00,$07,,$01(n,#R($7824+n), , and ).
  $6CD1,$02 Set a counter in #REGb for #N$08 states.
@ $6CD3 label=GameInitialisation_ClearLoop
  $6CD3,$02 Clear this state.
  $6CD5,$01 Move on to the next state.
  $6CD6,$02 Decrease the counter by one and loop back to #R$6CD3 until all of
. the states are clear.
N $6CD8 Put the player at the start of the level.
  $6CD8,$07 Write #R$A100(#N$A113) to *#R$782E.
  $6CDF,$03 Write #N$03 to *#R$7830.
  $6CE2,$06 Write #R$BB00 to *#R$7831.
  $6CE8,$03 Write #N$0B to *#R$7833.
  $6CEB,$03 Write #N$00 to *#R$7834.
  $6CEE,$03 Call #R$6500.
  $6CF1,$02 Set #REGl to column #N$10 for the left-hand edge of the playarea,
. which is #N$03 columns behind the player.
N $6CF3 See #R$E800.
  $6CF3,$07 Jump to #R$6D11 if the game is not in "demo mode" (the high-order
. byte of #R$782C does not contain #R$73B7(#N$73)).
N $6CFA Demo mode starts further along the level. Move left from column #N$E0
. until there's somewhere suitable for the player to start: either block
. #N($01), or blocks #N$2E to #N$31.
  $6CFA,$03 Point #REGhl at #R$A1E0.
@ $6CFD label=GameInitialisation_DemoStartLoop
  $6CFD,$01 Fetch the terrain block.
  $6CFE,$01 Move left one column.
  $6CFF,$03 Jump to #R$6D0A if this is block #N$01.
  $6D02,$04 Jump back to #R$6CFD to try again if this is block #N$32 or higher.
  $6D06,$04 Jump back to #R$6CFD to try again if this is lower than block #N$2E.
N $6D0A This is where the player starts.
@ $6D0A label=GameInitialisation_StoreDemoStart
  $6D0A,$02 Set #REGa to the column of this block, as #REGl has already moved
. past it.
  $6D0C,$03 Write this to the low byte of *#R$782E.
  $6D0F,$02 Move left two more columns, so that the playarea starts #N$03
. columns behind the player.
N $6D11 Draw the playarea.
@ $6D11 label=GameInitialisation_DrawPlayarea
  $6D11,$02 Set #REGh to the first row of the level, #R$9E00(#N$9E).
  $6D13,$01 Set the scroll phase in #REGa to #N($00).
  $6D14,$03 Call #R$6800.
N $6D17 Everything is ready, so start the game on the next frame.
@ $6D17 label=GameInitialisation_StartGame
  $6D17,$04 Set #REGa to the value which *#SKOOLKID$5C78(FRAMES) will have when
. the next frame starts.
  $6D1B,$03 Jump to #R$EBF6.

> $6D1E @org
c $6D1E Alias: Initialise Game
@ $6D1E label=Alias_InitialiseGame
  $6D1E,$03 Jump to #R$E80E.

u $6D21
C $6D21,$04 Set #REGsp to #N$FFFF.
C $6D25,$03 Jump to #R$6CAA.

c $6D28 Display Rev Counter
@ $6D28 label=DisplayRevCounter
R $6D28 A Speed
R $6D28 DE Attribute buffer address
  $6D28,$05 Flip the speed if the player is moving left, so that a higher number
. is always faster.
N $6D2D A higher number is now always faster.
@ $6D2D label=DisplayRevCounter_LookUp
  $6D2D,$06 Look up the position of the rev counter in #R$B4BC.
  $6D33,$06 Jump to #R$6D42 if *#R$7829 is not zero (the player is braking).
  $6D39,$03 Fetch the current input from *#R$7828.
  $6D3C,$02,b$01 Keep only bits 0-1.
  $6D3E,$02 Jump to #R$6D42 if neither left nor right is being pressed.
  $6D40,$02 The player is accelerating, so increase the revs.
N $6D42 Use this position for both the rev counter and the engine sound.
@ $6D42 label=DisplayRevCounter_Store
  $6D42,$04 Write the revs to *#R$7835, which also sets the pitch of the engine.
  $6D46,$03 Jump to #R$6893 to copy the attributes to the screen.

c $6D49 Play Engine Sound
@ $6D49 label=PlayEngineSound
D $6D49 Fills the rest of the frame with sound. This doesn't return, because
. #R$EC00 jumps to the game loop as soon as the next frame starts.
  $6D49,$07 Set *#R$785A to the value which *#SKOOLKID$5C78(FRAMES) will have
. when the next frame starts.
N $6D50 Pick between noise and the engine. Whichever it is plays in an endless
. loop, which only stops when #R$EC00 finds that the next frame has started.
@ $6D50 label=PlayEngineSound_TestAction
  $6D50,$03 Point #REGhl at #R$782A.
  $6D53,$04 Jump to #R$6D5E if the player has crashed.
  $6D57,$05 Jump to #R$6D77 if *#R$7829 is zero (the player isn't braking).
  $6D5C,$02 Set #REGa to #N($02), for the sound of the brakes.
N $6D5E Play noise for crashing or braking. Bits 0-2 of #REGa also set the
. border, so it's #INK$02 while the player is braking.
N $6D5E #HTML(#AUDIO0(brakes.wav)(#INCLUDE(Brakes)))
@ $6D5E label=PlayNoise
  $6D5E,$02 Point #REGhl at #R$78CC.
  $6D60,$02 Set a counter in #REGb for #N$02 notes.
N $6D62 Each note is a length, followed by a delay which sets the pitch.
@ $6D62 label=PlayNoise_NoteLoop
  $6D62,$01 Fetch the length of the note.
  $6D63,$01 Move on to the delay.
@ $6D64 label=PlayNoise_CycleLoop
  $6D64,$01 Fetch the delay.
  $6D65,$02 Send #REGa to the speaker (port #N$FE).
  $6D67,$02,b$01 Flip the speaker bit (bit 4) for next time.
@ $6D69 label=PlayNoise_DelayLoop
  $6D69,$03 Count the delay down to zero.
  $6D6C,$03 Call #R$EC00.
  $6D6F,$03 Jump back to #R$6D64 until the note has finished.
  $6D72,$01 Move on to the next note.
  $6D73,$02 Decrease the note counter by one and loop back to #R$6D62 until both
. notes have been played.
  $6D75,$02 Jump to #R$6D5E to start again.
N $6D77 The bike is running normally, so play the engine. The pitch depends on
. the revs.
N $6D77 This is from a standing start, up to full speed.
N $6D77 #HTML(#AUDIO0(engine.wav)(#INCLUDE(Engine)))
@ $6D77 label=PlayEngine
  $6D77,$06 Set #REGc to *#R$7835 minus #N$9B. This gets smaller as the revs
. rise, which makes the pitch higher.
N $6D7D Every byte of #R$78CC is used as a delay here.
@ $6D7D label=PlayEngine_Loop
  $6D7D,$02 Set a counter in #REGd for #N$14 delays.
  $6D7F,$02 Point #REGhl at #R$78CC.
  $6D81,$01 Start with the speaker off, and the border set to #INK$00.
N $6D82 Flip the speaker once for each delay.
@ $6D82 label=PlayEngine_NoteLoop
  $6D82,$01 Set a counter in #REGb for the number of times to repeat the delay.
  $6D83,$02 Send #REGa to the speaker (port #N$FE).
  $6D85,$02,b$01 Flip the speaker bit (bit 4) for next time.
@ $6D87 label=PlayEngine_CycleLoop
  $6D87,$01 Fetch the delay.
@ $6D88 label=PlayEngine_DelayLoop
  $6D88,$03 Count the delay down to zero.
  $6D8B,$03 Call #R$EC00.
  $6D8E,$02 Decrease the repeat counter by one and loop back to #R$6D87 until
. it's zero.
  $6D90,$01 Move on to the next delay.
  $6D91,$03 Jump back to #R$6D82 until all of the delays have been used.
  $6D94,$02 Jump to #R$6D7D to start again.

c $6D96 Clear Half Character Block
@ $6D96 label=ClearHalfCharacterBlock
D $6D96 Blanks the half row which is left over above or below a sprite drawn by
. #R$6DA8, and saves what was there to the sprite background buffer.
R $6D96 HL Screen buffer address of the top pixel line to blank
R $6D96 O:HL Screen buffer address of the last pixel line
N $6D96 The background only uses every other pixel line, so there are just two
. of them to save and blank.
  $6D96,$01 Fetch the first line of the background.
  $6D97,$02 Blank this line.
  $6D99,$01 Switch to the shadow registers.
  $6D9A,$01 Save the line to the sprite background buffer.
  $6D9B,$01 Move to the next position in the background buffer.
  $6D9C,$01 Switch back to the normal registers.
  $6D9D,$02 Move down two pixel lines.
  $6D9F,$01 Fetch the second line of the background.
  $6DA0,$02 Blank this line.
  $6DA2,$01 Switch to the shadow registers.
  $6DA3,$01 Save the line to the sprite background buffer.
  $6DA4,$01 Move to the next position in the background buffer.
  $6DA5,$01 Switch back to the normal registers.
  $6DA6,$01 Move down one more pixel line.
  $6DA7,$01 Return.

c $6DA8 Draw Sprite Half A Row Higher
@ $6DA8 label=DrawHalfRowSprite
D $6DA8 Draws a sprite half a character row (#N$04 pixels) higher than #R$692C
. does. Setting bit 5 of a sprite ID gives the same sprite data, but drawn by
. this routine instead.
N $6DA8 The sprite is made of columns of character blocks. Each column starts
. with its offset from the last block drawn.
  $6DA8,$01 Fetch the column offset.
@ $6DA9 label=DrawHalfRowSprite_ColumnLoop
  $6DA9,$01 Move to the row offset.
  $6DAA,$02 Add the column offset to the screen column.
  $6DAC,$01 Fetch the row offset.
  $6DAD,$01 Move to the pixel data.
  $6DAE,$03 Add the row offset to the screen row, and move up one row. Each
. block starts from the bottom half of the row above.
N $6DB1 Check if this block is on the screen.
@ $6DB1 label=DrawHalfRowSprite_TestPosition
  $6DB1,$04 Jump to #R$6DBA if the row is #N$10 or higher.
  $6DB5,$05 Jump to #R$6DCF if the column is lower than #N$20.
N $6DBA The block is off the screen, so skip it.
@ $6DBA label=DrawHalfRowSprite_SkipBlock
  $6DBA,$06 Move past the #N($0008,$04,$04) bytes of pixel data for this block.
  $6DC0,$01 Move down one row.
N $6DC1 Check for the end of the column (#N$FF).
@ $6DC1 label=DrawHalfRowSprite_TestTerminator
  $6DC1,$02 Set the zero flag if this is the end of the column.
  $6DC3,$01 Fetch the screen row.
  $6DC4,$02 Jump back to #R$6DB1 if there's another block in this column.
N $6DC6 The column is finished, so check for the end of the sprite (#N$80).
@ $6DC6 label=DrawHalfRowSprite_TestEnd
  $6DC6,$01 Move past the end of the column.
  $6DC7,$05 Jump back to #R$6DA9 if this isn't the end of the sprite.
  $6DCC,$03 Jump to #R$68EC.
N $6DCF The block is on the screen, so draw it. First, convert the row and
. column into a screen buffer address.
@ $6DCF label=DrawHalfRowSprite_DrawBlock
  $6DCF,$03 Add the row to the high byte of the screen buffer.
  $6DD2,$02,b$01 Keep only bits 3 and 6, which select the third of the screen.
  $6DD4,$01 Store the high byte of the address in #REGh.
  $6DD5,$04 Fetch the row again, and multiply it by #N$20.
  $6DD9,$02,b$01 Keep only bits 5-7, which are the row within this third of the
. screen.
  $6DDB,$02 Add the column, and store the low byte of the address in #REGl.
  $6DDD,$03 Call #R$6D96 to blank the top half of this row.
  $6DE0,$01 Move down to the bottom half of the row.
N $6DE1 The top half of each block goes in the bottom half of the row.
@ $6DE1 label=DrawHalfRowSprite_DrawTop
  $6DE1,$03 Call #R$68F6.
  $6DE4,$03 Call #R$6910.
  $6DE7,$01 Move down one row.
  $6DE8,$05 Jump to #R$6DF3 if this row is lower than #N($10), so is still on
. the screen.
  $6DED,$04 The bottom half of the block is off the screen, so skip its #N$04
. bytes.
  $6DF1,$02 Jump back to #R$6DC1.
N $6DF3 Work out the screen address for the next row down.
@ $6DF3 label=DrawHalfRowSprite_NextRow
  $6DF3,$02 Add the row to the high byte of the screen buffer.
  $6DF5,$02,b$01 Keep only bits 3 and 6, which select the third of the screen.
  $6DF7,$01 Store the high byte of the address in #REGh.
  $6DF8,$04 Fetch the row again, and multiply it by #N$20.
  $6DFC,$02,b$01 Keep only bits 5-7, which are the row within this third of the
. screen.
  $6DFE,$02 Add the column, and store the low byte of the address in #REGl.
  $6E00,$03 Call #R$68F6 to draw the bottom half of the block in the top half of
. the row.
  $6E03,$01 Move down to the bottom half of the row.
  $6E04,$04 Jump back to #R$6DE1 if there's another block in this column.
  $6E08,$03 Call #R$6D96 to blank the bottom half of this row.
  $6E0B,$03 Call #R$6910.
  $6E0E,$02 Jump back to #R$6DC6.

u $6E10
  $6E10,$08

c $6E18 Handler: Player Crash
@ $6E18 label=Handler_PlayerCrash
D $6E18 Plays the crash animation one step at a time, then spends a life and
. puts the player back on the bike.
N $6E18 Each step of the animation is two bytes: a sprite ID, then the movement
. and delay. A sprite ID of #N$F0 or higher ends the animation.
  $6E18,$03 Call #R$68AD.
  $6E1B,$03 Point #REGhl at the current step, using *#R$783A.
  $6E1E,$01 Fetch the sprite ID.
  $6E1F,$04 Jump to #R$6E57 if this is the end of the animation (#N$F0 or
. higher).
  $6E23,$03 Write the sprite ID to *#R$7834.
N $6E26 The second byte holds the delay in bits 0-3, and the movement in bits
. 4-7.
  $6E26,$01 Move to the movement and delay byte.
  $6E27,$01 Fetch the movement and delay byte.
  $6E28,$02,b$01 Keep only the delay (bits 0-3).
  $6E2A,$03 Write the delay to *#R$781A.
  $6E2D,$01 Fetch the movement and delay byte again.
  $6E2E,$01 Move to the next step.
  $6E2F,$03 Store the position of the next step at *#R$783A.
N $6E32 Move the player up a row if bit 7 is set.
  $6E32,$03 Point #REGhl at #R$7833.
  $6E35,$01 Rotate the "move up" bit into the carry flag.
  $6E36,$02 Jump to #R$6E39 if the player isn't moving up.
  $6E38,$01 Move the player up one row.
N $6E39 Move the player down a row if bit 6 is set.
@ $6E39 label=PlayerCrash_TestMoveDown
  $6E39,$01 Rotate the "move down" bit into the carry flag.
  $6E3A,$02 Jump to #R$6E3D if the player isn't moving down.
  $6E3C,$01 Move the player down one row.
N $6E3D Scroll the playarea left if bit 5 is set.
@ $6E3D label=PlayerCrash_TestScrollLeft
  $6E3D,$01 Rotate the "scroll left" bit into the carry flag.
  $6E3E,$02 Jump to #R$6E48 if the playarea isn't scrolling left.
  $6E40,$03 Call #R$659C.
  $6E43,$03 Call #R$67E9.
  $6E46,$02 Jump to #R$6E51.
N $6E48 The playarea isn't scrolling left, so check if it's scrolling right
. instead (bit 4).
@ $6E48 label=PlayerCrash_TestScrollRight
  $6E48,$01 Rotate the "scroll right" bit into the carry flag.
  $6E49,$02 Jump to #R$6E51 if the playarea isn't scrolling right.
  $6E4B,$03 Call #R$6650.
  $6E4E,$03 Call #R$67E9.
N $6E51 Show this step of the animation until the next frame. #R$6C00 then calls
. this routine again for the next step.
@ $6E51 label=PlayerCrash_DrawPlayer
  $6E51,$03 Call #R$6B2D.
  $6E54,$03 Call #R$6D50. This never returns, as it jumps to the game loop on
. the next frame.
N $6E57 The animation is over, so spin the "carousel" next to the player. Bits
. 0-3 of the terminator hold its column relative to the player, with #N$08
. added.
@ $6E57 label=StartCarouselAnimation
  $6E57,$01 Stash the terminator on the stack.
  $6E58,$06 No operation.
  $6E5E,$03 Call #R$6B2D.
  $6E61,$01 Restore the terminator from the stack.
  $6E62,$02,b$01 Keep only the column (bits 0-3).
  $6E64,$02 Subtract #N($08), so that the column can be to either side of the
. player.
  $6E66,$01 Store the relative column in #REGb.
N $6E67 The player is drawn at a different column for each direction.
  $6E67,$05 Test the direction bit of *#R$7822.
  $6E6C,$02 Start with the column for a player facing left (#N$12).
  $6E6E,$02 Jump to #R$6E72 if the player is facing left.
N $6E70 The player is facing right.
  $6E70,$02 Use the column for a player facing right instead (#N$0D).
N $6E72 Convert the column and row to a screen buffer address.
@ $6E72 label=Carousel_SetColumn
  $6E72,$01 Add the relative column.
  $6E73,$01 Store the carousel column in #REGl.
  $6E74,$03 Fetch the player's row from *#R$7833.
  $6E77,$02 Move up two rows from the player.
  $6E79,$02 Start with the top third of the screen: #N$4000 (screen buffer).
  $6E7B,$04 Jump to #R$6E81 if the carousel row is lower than #N$08.
  $6E7F,$02 Use the middle third of the screen instead: #N$4800 (screen buffer).
N $6E81 Each row is #N$20 bytes further on.
@ $6E81 label=Carousel_SetRow
  $6E81,$02,b$01 Keep only the row within this third of the screen (bits 0-2).
  $6E83,$03 Multiply the row by #N$20.
  $6E86,$01 Add the carousel column.
  $6E87,$01 Complete the screen buffer address in #REGhl.
  $6E88,$01 Stash the screen buffer address on the stack.
N $6E89 Draw the carousel, which is #N$04 bytes wide and #N$08 pixel lines tall.
  $6E89,$02 Move left two columns, to the left-hand side of the carousel.
  $6E8B,$03 Point #REGde at #R$78E0.
  $6E8E,$02 Set a counter in #REGc of #N$28. Every line takes #N$05 off this:
. #N$04 from the copying and #N$01 at the end of the line.
  $6E90,$01 Swap these over, so that the graphic is the source and the screen
. buffer is the destination.
N $6E91 Copy one pixel line of the carousel.
@ $6E91 label=Carousel_CopyRowLoop
  $6E91,$02 Set a counter in #REGb of #N$04 bytes in each line.
@ $6E93 label=Carousel_CopyByteLoop
  $6E93,$02 Copy a byte of the carousel to the screen buffer.
  $6E95,$02 Decrease the byte counter by one and loop back to #R$6E93 until the
. whole line has been copied.
  $6E97,$04 Move back to the left-hand side of the carousel.
  $6E9B,$01 Move down one pixel line.
  $6E9C,$01 Decrease the line counter by one.
  $6E9D,$02 Jump back to #R$6E91 until all the lines have been copied.
N $6E9F Find the attributes for the third of the screen that the carousel is in.
  $6E9F,$04 Set the carry flag if the carousel is in the top third of the
. screen.
  $6EA3,$03 Point #REGde at the same position in either #N$5800 (attribute
. buffer) or #N$5900 (attribute buffer).
N $6EA6 Paint the carousel.
  $6EA6,$02 Set a counter in #REGb of #N$04 for the width of the carousel.
  $6EA8,$02 Set the colour of the carousel to #COLOUR$06.
@ $6EAA label=ColourCarousel_Loop
  $6EAA,$01 Write the attribute byte to the attribute buffer address in *#REGde.
  $6EAB,$01 Move to the next attribute buffer position.
  $6EAC,$02 Decrease the carousel width counter by one and loop back to #R$6EAA
. until all of the carousel has been painted.
  $6EAE,$01 Restore the carousel's screen buffer address from the stack.
N $6EAF Play the "player dead" audio.
N $6EAF #HTML(#AUDIO0(dead.wav)(#INCLUDE(Dead)))
  $6EAF,$02 Set a counter in #REGb of #N$14 for the number of times to play the
. sound and turn the carousel.
@ $6EB1 label=Handler_PlayerDead
  $6EB1,$02 Stash the counter and the screen buffer address on the stack.
  $6EB3,$01 Use the counter to pick the border colour.
  $6EB4,$02,b$01 Keep only the border colour (bits 0-2).
  $6EB6,$02 Start with the longest delay between speaker flips.
N $6EB8 The delay gets shorter after every flip of the speaker, so the pitch
. rises.
@ $6EB8 label=PlayAudioDead
  $6EB8,$02 Set the border colour and send the speaker bit to the speaker.
  $6EBA,$02,b$01 Flip the speaker (bit 4) on/ off.
  $6EBC,$01 Copy the delay into #REGb.
@ $6EBD label=AudioDead_Loop
  $6EBD,$02 Keep looping back to #R$6EBD until the delay is over.
  $6EBF,$01 Shorten the delay by one.
  $6EC0,$02 Jump back to #R$6EB8 until there's no delay left.
N $6EC2 Turn the carousel, by rotating its middle two columns left by #N$04
. pixels.
  $6EC2,$02 Set a counter in #REGb of #N$08 for the height of the carousel.
@ $6EC4 label=Carousel_Loop
  $6EC4,$01 Start with no pixels to move in from the right.
  $6EC5,$02 Shift the right-hand byte left by #N$04 pixels.
  $6EC7,$01 Move to the left-hand byte.
  $6EC8,$02 Shift the left-hand byte left by #N$04 pixels, moving in those which
. came out of the right-hand byte.
  $6ECA,$01 Move back to the right-hand byte.
  $6ECB,$02 Wrap the pixels which came out of the left-hand byte around to the
. right-hand byte.
  $6ECD,$01 Move down one pixel line.
  $6ECE,$02 Decrease the line counter by one and loop back to #R$6EC4 until the
. whole carousel has been turned.
  $6ED0,$02 Restore the screen buffer address and the counter from the stack.
  $6ED2,$02 Decrease the counter by one and loop back to #R$6EB1 until the sound
. is over.
N $6ED4 Put the player back at the last safe place, but facing the opposite
. direction to the one they arrived in.
@ $6ED4 label=RestartPlayer
  $6ED4,$03 Call #R$68AD.
  $6ED7,$05 Test the direction bit of *#R$7838.
N $6EDC Start with the values for facing right. None of these affect the flags.
  $6EDC,$03 Point #REGhl at the first terrain section in #R$BB00.
  $6EDF,$02 Set #REGa to the slowest speed for moving right (#N$80).
  $6EE1,$02 Jump to #R$6EE6 if the player arrived moving left.
N $6EE3 The player arrived moving right, so face left instead.
  $6EE3,$01 Change the speed to the slowest for moving left (#N$7F).
  $6EE4,$02 Point #REGhl at the second terrain section.
N $6EE6 The zero flag is still set if the player is going to face right.
@ $6EE6 label=RestartPlayer_SetTerrain
  $6EE6,$03 Write the terrain section to *#R$7831.
  $6EE9,$05 Write #N$03 to *#R$7830.
  $6EEE,$02 Jump to #R$6EF1 if the player is facing right.
  $6EF0,$01 Change the position to #N$04 for a player facing left.
N $6EF1 Set #R$7821, #R$7822 and #R$7823 to the new speed.
@ $6EF1 label=RestartPlayer_SetSpeed
  $6EF1,$02 Point #REGhl at #R$7821.
  $6EF3,$02 Set a counter in #REGb of #N$03 speeds to write.
@ $6EF5 label=RestartPlayer_SpeedLoop
  $6EF5,$01 Write the new speed.
  $6EF6,$01 Move to the next speed.
  $6EF7,$02 Decrease the counter by one and loop back to #R$6EF5 until all the
. speeds have been written.
N $6EF9 Clear the #N$08 states from #R$7824 to #R$782B, which includes the crash
. in #R$782A.
  $6EF9,$02 Set a counter in #REGb of #N$08 states to clear.
@ $6EFB label=RestartPlayer_ClearLoop
  $6EFB,$02 Clear the state.
  $6EFD,$01 Move to the next state.
  $6EFE,$02 Decrease the counter by one and loop back to #R$6EFB until all the
. states have been cleared.
  $6F00,$04 Write #N$01 to *#R$781A.
  $6F04,$06 Write #N($0000,$04,$04) to both *#R$7814 and *#R$7815.
  $6F0A,$06 Write *#R$7836 to *#R$782E.
N $6F10 Work out how many columns there are from the left-hand side of the
. playarea to the player.
  $6F10,$02 Test the direction bit of the new speed.
  $6F12,$02 Set the distance in #REGb to #N$03 columns, for a player facing
. right.
  $6F14,$02 Jump to #R$6F17 if the player is facing right.
  $6F16,$01 Use #N$04 columns for a player facing left.
N $6F17 Work out the player's row on the screen. Each section of the level is
. #N$05 rows tall.
@ $6F17 label=RestartPlayer_SetRow
  $6F17,$03 Fetch the high byte of the level position, less #N$99.
@ $6F1A label=RestartPlayer_RowLoop
  $6F1A,$04 Keep looping back to #R$6F1A to subtract #N$05 rows, until this goes
. below #N$00.
  $6F1E,$02 Add #N$05 back on, to leave the row within the section.
  $6F20,$03 Each level row is #N$04 character rows tall, so multiply by #N$04
. and subtract one.
  $6F23,$03 Write the player's row to *#R$7833.
N $6F26 Find the top row of the section which the player is in.
  $6F26,$02 Start from the first section, #R$9E00.
@ $6F28 label=RestartPlayer_PageLoop
  $6F28,$05 Keep looping back to #R$6F28 to move down #N$05 rows, until this
. isn't above the player.
  $6F2D,$03 Move back up to the top row of the section.
  $6F30,$03 Move left from the player to the left-hand side of the playarea.
  $6F33,$02 Jump to #R$6F39 if this is still in the same section.
  $6F35,$04 Move back to the previous section.
N $6F39 Draw the level at this position, then carry on with the game.
@ $6F39 label=RestartPlayer_DrawPlayarea
  $6F39,$01 Start with a scroll phase of #N$00.
  $6F3A,$03 Call #R$6800.
  $6F3D,$03 Call #R$7552.
  $6F40,$03 Call #R$6D17. This never returns, as it jumps to the game loop on
. the next frame.

u $6F43

c $6F4A Handler: Hit Wall
@ $6F4A label=Handler_HitWall
D $6F4A Starts the crash for riding into a wall.
  $6F4A,$03 Point #REGhl at #R$BC80.
  $6F4D,$07 Jump to #R$6F56 if the player is moving right (bit 7 of *#R$7822 is
. set).
  $6F54,$02 Point #REGhl at #R$BC8F instead.
N $6F56 Start the crash.
@ $6F56 label=HitWallMovingRight
  $6F56,$03 Write the crash sequence to *#R$783A.
  $6F59,$05 Write #N$04 to *#R$782A.
  $6F5E,$01 Return.

u $6F5F

c $6F62 Store Level Progress
@ $6F62 label=StoreLevelProgress
D $6F62 Stores the player's place in the level. If it's a safe place to restart
. from, then it's also used after the player crashes.
R $6F62 HL Level position
  $6F62,$03 Write the level position to *#R$782E.
  $6F65,$01 Keep #REGa in #REGc, as the calling routine still needs it.
N $6F66 The player can only restart from block #N($01), or blocks #N$2A to
. #N$31.
  $6F66,$01 Fetch the terrain block at this position.
  $6F67,$01 Take one off the block, so that block #N$01 gives zero.
  $6F68,$02 Jump to #R$6F72 if this is block #N$01.
  $6F6A,$04 Jump to #R$6F7B if this is lower than block #N$2A.
  $6F6E,$04 Jump to #R$6F7B if this is block #N$32 or higher.
N $6F72 This is a safe place to restart from.
@ $6F72 label=StoreLevelProgress_RestartPoint
  $6F72,$03 Write the level position to *#R$7836.
  $6F75,$06 Write *#R$7822 to *#R$7838.
N $6F7B Tidy up and finish.
@ $6F7B label=StoreLevelProgress_Return
  $6F7B,$01 Restore #REGa from #REGc.
  $6F7C,$01 Return.

c $6F7D Handler: Hit Hump
@ $6F7D label=Handler_HitHump
D $6F7D Starts the crash for riding into a hump, unless the player is doing a
. wheelie.
  $6F7D,$03 Fetch *#R$7834.
N $6F80 #TABLE(default,centre,centre,centre,centre)
. { =h Direction | =h Wheelie Range | =h Byte | =h Bits }
. { =r4 Left | =h Normal (no wheelie) | #N$48 | #EVAL($48,$02,$08) }
. { =h Mid-Low | #N$49 | #EVAL($49,$02,$08) }
. { =h Mid-High | #N$4A | #EVAL($4A,$02,$08) }
. { =h Max (full wheelie) | #N$4B | #EVAL($4B,$02,$08) }
. { =r4 Right | =h Normal (no wheelie) | #N$08 | #EVAL($08,$02,$08) }
. { =h Mid-Low | #N$09 | #EVAL($09,$02,$08) }
. { =h Mid-High | #N$0A | #EVAL($0A,$02,$08) }
. { =h Max (full wheelie) | #N$0B | #EVAL($0B,$02,$08) }
. TABLE#
  $6F80,$02,b$01 Keep only bits 0-2, which are the height of the wheelie.
  $6F82,$01 Return if the player is doing a wheelie.
  $6F83,$05 Write #N$05 to *#R$782A.
  $6F88,$03 Fetch *#R$7834 again.
  $6F8B,$02,b$01 Keep only the direction bit (bit 6).
  $6F8D,$03 Point #REGhl at #R$BD0E.
  $6F90,$02 Jump to #R$6F94 if the player is moving right.
  $6F92,$02 Point #REGhl at #R$BD21 instead.
N $6F94 Start the crash.
@ $6F94 label=HitHumpMovingRight
  $6F94,$03 Write the crash sequence to *#R$783A.
  $6F97,$01 Return.

u $6F98

c $6F99 Handler: Ice
@ $6F99 label=Handler_Ice
N $6F99 If you hit ice too fast the bike will slide (crash) and you fall off.
N $6F99 The parameters are; #TABLE(default,centre,centre,centre,centre)
. { =h,r2 Direction | =h,c2 Bike Range | =h,r2 Crash Point }
. { =h Lowest | =h Highest }
. { Left | #N$69 | #N$7F | < #N$6F }
. { Right | #N$80 | #N$96 | >= #N$90 }
. TABLE#
  $6F99,$03 Fetch the speed from *#R$7822.
  $6F9C,$04 Jump to #R$6FAA if the player is moving right too fast (#N$90 or
. higher).
  $6FA0,$04 Jump to #R$6FAA if the player is moving left too fast (lower than
. #N$6F).
N $6FA4 The speed is safe, but changing speed on the ice also makes the bike
. slide.
  $6FA4,$03 Fetch *#R$7828.
  $6FA7,$02,b$01 Keep only bits 0-1.
  $6FA9,$01 Return if neither left nor right is being pressed.
N $6FAA The bike slides, so start the crash.
@ $6FAA label=Initialise_CrashIce
  $6FAA,$05 Write #N$06 to *#R$782A.
  $6FAF,$03 Point #REGhl at #R$BDB8.
  $6FB2,$07 Jump to #R$6FBB if the player is moving right (bit 7 of *#R$7822 is
. set).
  $6FB9,$02 Point #REGhl at #R$BDC7 instead.
N $6FBB Store the crash sequence for this direction.
@ $6FBB label=CrashIceMovingRight
  $6FBB,$03 Write the crash sequence to *#R$783A.
  $6FBE,$01 Return.

u $6FBF

c $6FC0 Handler: Jumps
@ $6FC0 label=Handler_Jumps
D $6FC0 If you hit a jump too fast or too slow the bike will crash.
N $6FC0 #REGde picks one of the four crash animations in #R$BD34. #N$00 is for
. moving right too fast.
  $6FC0,$03 Set the offset in #REGde to #N($0000,$04,$04).
  $6FC3,$03 Fetch the player's speed from *#R$7822.
N $6FC6 Check if the speed was too fast.
N $6FC6 The parameters are quite wide;
. #TABLE(default,centre,centre,centre,centre)
. { =h,r2 Direction | =h,c2 Bike Range | =h,r2 Crash Point }
. { =h Lowest | =h Highest }
. { Left | #N$69 | #N$7F | < #N$6A }
. { Right | #N$80 | #N$96 | >= #N$96 }
. TABLE#
  $6FC6,$04 Jump to #R$6FDE if the speed is #N$96 or higher.
  $6FCA,$02 Set the offset to #N($42), for moving left too fast.
  $6FCC,$04 Jump to #R$6FDE if the speed is lower than #N$6A.
  $6FD0,$02 Set the offset to #N($23), for moving right too slowly.
N $6FD2 Check if the speed was too slow.
N $6FD2 The parameters are again, quite wide;
. #TABLE(default,centre,centre,centre,centre)
. { =h,r2 Direction | =h,c2 Bike Range | =h,r2 Crash Point }
. { =h Lowest | =h Highest }
. { Left | #N$69 | #N$7F | >= #N$70 }
. { Right | #N$80 | #N$96 | < #N$90 }
. TABLE#
  $6FD2,$03 Return if the speed is #N$90 or higher, as the jump was successful.
  $6FD5,$03 Return if the speed is lower than #N($70), as the jump was
. successful.
  $6FD8,$04 Jump to #R$6FDE if the player is moving right.
  $6FDC,$02 Set the offset to #N($65), for moving left too slowly.
N $6FDE The player is going to crash. Look at the terrain ahead, to see if they
. land one row further down.
@ $6FDE label=Initialise_CrashJump
  $6FDE,$01 Rotate the direction bit into the carry flag.
  $6FDF,$03 Fetch the player's level position from *#R$782E.
  $6FE2,$02 Jump to #R$6FE6 if the player is moving right.
  $6FE4,$02 Move left two columns. The next instruction moves right again, so
. this is one column to the left overall.
N $6FE6 #REGhl is one column behind the terrain which is ahead of the player.
@ $6FE6 label=CrashJump_TestTerrain
  $6FE6,$01 Move right one column.
  $6FE7,$01 Fetch the terrain block which is ahead of the player.
  $6FE8,$03 Point #REGhl at #R$BD34.
  $6FEB,$04 Jump to #R$6FF2 if this is lower than block #N$43.
  $6FEF,$03 Point #REGhl at #R$C400 instead.
N $6FF2 Start the crash.
@ $6FF2 label=CrashJump_StoreSequence
  $6FF2,$01 Add the offset, to point to the animation which was picked above.
  $6FF3,$03 Write this to *#R$783A.
  $6FF6,$05 Write #N$04 to *#R$782A.
  $6FFB,$01 Return.

u $6FFC

c $6FFD Handler: Downhill
@ $6FFD label=Handler_Downhill
D $6FFD If you hit a downhill too fast the bike will launch (crash) and you fall
. off.
N $6FFD The parameters are quite wide though;
. #TABLE(default,centre,centre,centre,centre)
. { =h,r2 Direction | =h,c2 Bike Range | =h,r2 Crash Point }
. { =h Lowest | =h Highest }
. { Left | #N$69 | #N$7F | < #N$6A }
. { Right | #N$80 | #N$96 | >= #N$96 }
. TABLE#
  $6FFD,$03 Fetch the player's speed from *#R$7822.
  $7000,$04 Jump to #R$7007 if the speed is #N$96 or higher.
  $7004,$03 Return if the speed is #N$6A or higher, as the player isn't going
. too fast.
N $7007 The player is going to crash. The animation depends on the terrain which
. is ahead of them, one row further down.
@ $7007 label=Initialise_CrashDownhill
  $7007,$03 Point #REGhl at #R$BC9E.
  $700A,$04 Fetch the player's level position from *#R$782E.
  $700E,$01 Move down one row.
  $700F,$01 Keep a copy of the speed in #REGb.
  $7010,$05 Write #N$03 to *#R$782A.
  $7015,$04 Jump to #R$702D if the player is moving left.
N $7019 The player is moving right.
  $7019,$01 Move right one column.
  $701A,$02 Jump to #R$7020 if this is still in the same section of the level.
  $701C,$04 Move down #N$05 rows, to the next section.
N $7020 A longer animation is used if this is one of two particular blocks.
@ $7020 label=CrashDownhill_TestRight
  $7020,$01 Fetch the terrain block which is ahead of the player.
  $7021,$04 Jump to #R$7029 if this is block #N$0B.
  $7025,$04 Jump to #R$7043 if this isn't block #N$1E.
N $7029 The terrain ahead is block #N$0B or #N$1E.
@ $7029 label=CrashDownhill_SetRight
  $7029,$02 Point #REGhl at #R$BCB3 instead.
  $702B,$02 Jump to #R$7043.
N $702D The player is moving left.
@ $702D label=CrashDownhillMovingLeft
  $702D,$02 Point #REGhl at #R$BCD6 instead.
  $702F,$02 Move left one column, and keep the old column in #REGa.
  $7031,$03 Jump to #R$7038 if this is still in the same section of the level.
  $7034,$04 Move up #N$05 rows, to the previous section.
N $7038 Check the terrain in the same way as for moving right.
@ $7038 label=CrashDownhill_TestLeft
  $7038,$01 Fetch the terrain block which is ahead of the player.
  $7039,$04 Jump to #R$7041 if this is block #N$0A.
  $703D,$04 Jump to #R$7043 if this isn't block #N$1F.
N $7041 The terrain ahead is block #N$0A or #N$1F.
@ $7041 label=CrashDownhill_SetLeft
  $7041,$02 Point #REGhl at #R$BCEB instead.
N $7043 Start the crash.
@ $7043 label=CrashDownhill_StoreSequence
  $7043,$03 Write #REGhl to *#R$783A.
  $7046,$01 Return.

u $7047

c $7048 Handler: Refuel
@ $7048 label=Handler_Refuel
D $7048 Fills up the fuel tank, and removes the "GAS" sign so that it can only
. be used once.
  $7048,$05 Replace the "GAS" block at *#R$782E with plain ground (block #N$2E).
N $704D Work out where the sign is on the screen.
  $704D,$03 Fetch the player's row from *#R$7833.
  $7050,$02 Set the carry flag if this is in the top third of the screen.
  $7052,$02 Start with the top third of the screen: #N$4200 (screen buffer).
  $7054,$02 Jump to #R$7058 if the player is in the top third of the screen.
  $7056,$02 Use the middle third of the screen instead: #N$4A00 (screen buffer).
N $7058 The sign is above the player.
@ $7058 label=Refuel_FindSign
  $7058,$01 Move up one row.
  $7059,$02,b$01 Keep only bits 1-2, for an even row within this third of the
. screen.
  $705B,$03 Multiply the row by #N$20.
  $705E,$03 Add column #N($0D), and complete the screen buffer address in
. #REGhl.
N $7061 Blank the sign, which is #N$06 columns wide. The first row has three
. pairs of pixel lines to clear, and the second row has two.
  $7061,$02 Set a counter in #REGc of #N$03 lines for the first row.
  $7063,$02 Set the number of lines for the second row in #REGe.
N $7065 Blank one line of the sign.
@ $7065 label=Refuel_ClearRowLoop
  $7065,$02 Set a counter in #REGb of #N$06 columns.
  $7067,$01 Set #REGa to #N($00), which is blank.
@ $7068 label=Refuel_ClearByteLoop
  $7068,$01 Blank this column.
  $7069,$01 Move right one column.
  $706A,$02 Decrease the column counter by one and loop back to #R$7068 until
. the whole line is blank.
  $706C,$04 Move back to the first column.
  $7070,$02 Move down two pixel lines.
  $7072,$01 Decrease the line counter by one.
  $7073,$02 Jump back to #R$7065 until all the lines in this row are blank.
N $7075 Move on to the second row.
  $7075,$03 Move down one character row.
  $7078,$04 Move back up #N$08 pixel lines.
  $707C,$01 Set the line counter to the number of lines for the second row.
  $707D,$01 Decrease the number of lines for the next row. This reaches zero
. after the second row, which ends the loop.
  $707E,$02 Jump back to #R$7065 if there's still a row to clear.
  $7080,$06 Write #N$3400 to *#R$783C.
  $7086,$01 Return.

u $7087

c $7088 Contextual Random Number
@ $7088 label=ContextualRandomNumber
R $7088 H Seed value
R $7088 O:A Random number between #N$00-#N$FF
  $7088,$03 Call #R$6400.
  $708B,$01 Keep the random number in #REGe.
  $708C,$01 Get the seed number.
@ $708D label=CheckSeedNumber
  $708D,$04 Jump to #R$709B if the seed number in #REGh is lower than #N$9F.
  $7091,$02 Jump to #R$7097 if the seed number in #REGh is equal to #N$9F.
N $7093 Else, subtract #N$05 and loop back to try again.
  $7093,$02 Subtract #N$05 from the seed number.
  $7095,$02 Jump back to #R$708D.
N $7097 Return either #N$00 or #N$01 using bit 0 of the random number.
@ $7097 label=ReturnBoolean
  $7097,$01 Load the random number into #REGa.
  $7098,$02,b$01 Keep only bit 0, so that the result is either #N$00 or #N$01.
  $709A,$01 Return.
N $709B Just return the full random number between #N$00-#N$FF.
@ $709B label=ReturnFullValue
  $709B,$01 Return the random number from #REGe.
  $709C,$01 Return.

c $709D Move Object
@ $709D label=MoveObject
D $709D Moves one of the objects which are placed around the level. Each one
. uses #N$08 bytes.
R $709D HL Object pointer
  $709D,$04 Return if this object has been removed (bit 7 of the first byte is
. set).
  $70A1,$03 Decrease the delay counter, and return if it isn't zero yet.
  $70A4,$01 Load the first byte back into #REGa.
  $70A5,$02,b$01 Keep only bits 0-3, which hold how slowly the object moves.
  $70A7,$01 Reset the delay counter.
  $70A8,$06 Decrease the animation frame, and when it reaches zero reset it to
. #N$0E.
N $70AE Work out where the object is moving to.
@ $70AE label=MoveObject_Move
  $70AE,$09 Set #REGa to the direction: #N$FF for left, or #N$01 for right.
N $70B7 An object which isn't moving either way gets #N$00 here, so it stays
. where it is.
@ $70B7 label=MoveObject_AddDirection
  $70B7,$03 Add this to the position within the terrain section, and store it in
. #REGb.
  $70BA,$04 Jump to #R$70FF if the object has moved past the end of this
. section.
  $70BE,$0A Look up what happens at this position using the terrain section and
. #R$C300.
  $70C8,$04 Jump to #R$70EB if bit 5 is not set, as nothing is in the way.
  $70CC,$01 Move to the row byte.
N $70CD Turn the object around.
@ $70CD label=MoveObject_TurnAround
M $70CD,$04 Flip bit 7 of the row byte, so that the object faces the other way.
  $70CD,$01 Fetch the row byte.
  $70CE,$02,b$01 Flip bit 7, so that the object faces the other way.
  $70D0,$01 Write the row byte back.
  $70D1,$06 Fetch the third byte of the current terrain section, which holds the
. section for the opposite direction.
  $70D7,$02,b$01 Keep only bits 0-5.
  $70D9,$05 Convert this into a pointer to the new section, and store it.
  $70DE,$04 Swap the direction bits (5 and 6) over.
  $70E2,$05 Write these back to the first byte.
  $70E7,$04 Move to the position byte, and jump to #R$70AE to try again.
N $70EB Nothing is in the way, so store the new position.
@ $70EB label=MoveObject_StorePosition
  $70EB,$02 Write the position within the terrain section.
N $70ED Objects follow the terrain up and down, just like the player.
@ $70ED label=MoveObject_UpdateRow
  $70ED,$02 Move to the row byte.
  $70EF,$04 Move the object up one row if bit 7 of the terrain byte is set.
@ $70F3 label=MoveObject_TestMoveDown
  $70F3,$04 Move the object down one row if bit 6 of the terrain byte is set.
@ $70F7 label=MoveObject_SetHalfRow
  $70F7,$03 Clear the "half row" flag (bit 4).
  $70FA,$02,b$01 Keep only bit 4.
  $70FC,$02 Set the "half row" flag again if the terrain byte asks for it.
  $70FE,$01 Return.
N $70FF The object has reached the end of this terrain section.
@ $70FF label=MoveObject_LeaveSection
  $70FF,$05 Fetch the low byte of the object's level position, and move back to
. the row byte.
  $7104,$02,b$01 Keep only bits 0-4, which hold the column.
  $7106,$04 Jump to #R$710E if this isn't column #N$1E.
  $710A,$04 Jump to #R$70CD to turn around if the object is moving right, as
. this is the end of the level.
N $710E This isn't the end of the level, so check for the start.
@ $710E label=MoveObject_TestStart
  $710E,$04 Jump to #R$7116 if this isn't column #N$08.
  $7112,$04 Jump to #R$70CD to turn around if the object is moving left, so that
. it stays away from the start.
N $7116 Move the object on to the next section of the level.
@ $7116 label=MoveObject_NextSection
  $7116,$02 Set the side the object enters from to #N$01 (it's moving right).
  $7118,$02 Move the level position right by one column.
  $711A,$04 Jump to #R$7122 if the object is moving right.
  $711E,$04 Move the level position left by one column instead, and set the side
. the object enters from to #N$04.
N $7122 Wrap the position around, so that it fits in the next section.
@ $7122 label=MoveObject_WrapPosition
  $7122,$03 Move to the position byte.
  $7125,$02,b$01 Keep only bits 0-2.
  $7127,$02 Store the new position within the terrain section, and keep a copy
. in #REGb.
  $7129,$02 Move to the terrain section pointer, and stash this address on the
. stack.
  $712B,$05 Fetch the third byte of the terrain section which the object is
. leaving.
  $7130,$03 Move to the high byte of the level position.
  $7133,$03 Jump to #R$713B if bit 7 is set, as the section leads up a row.
  $7136,$02 Move down one row.
  $7138,$03 Jump to #R$713D if bit 6 is set, as the section leads down a row.
N $713B This section doesn't lead down.
@ $713B label=MoveObject_MoveUpRow
  $713B,$02 Move up one row, or undo the move down if the section stays on the
. same row.
N $713D The object is now in its new place in the level, so find the terrain
. section for it.
@ $713D label=MoveObject_FindSection
  $713D,$04 Multiply the entry side by #N($03), as each side has three routes.
  $7141,$04 Load the level position into #REGhl.
  $7145,$03 Call #R$6400.
  $7148,$02,b$01 Keep only bits 2-3.
  $714A,$02 Jump to #R$714E if neither of these bits is set.
  $714C,$02,b$01 Flip bits 2-3, so that up and down are never both set.
N $714E The random number has bit 2 set for down, bit 3 set for up, or neither
. for straight on.
@ $714E label=MoveObject_StoreSection
  $714E,$03 Call #R$699A to choose a route, using the random number in place of
. the player's input.
  $7151,$02 Restore the address of the terrain section pointer from the stack.
  $7153,$02 Store the new terrain section.
  $7155,$07 Look up the start of the new section, using the position from
. *#REGhl.
  $715C,$02 Jump to #R$70ED.
N $715E Unused.
  $715E,$03 No operation.

c $7161 Check Demo Mode
@ $7161 label=Check_DemoMode
  $7161,$03 Call #R$7535.
  $7164,$03 Jump to #R$6ED4.

u $7167

c $716E Draw Objects
@ $716E label=DrawObjects
D $716E Draws the objects in this part of the level which are on the screen.
  $716E,$0C Work out how far the screen has scrolled, using #R$7817 and #R$7819,
. and store it in #REGc.
  $717A,$03 Fetch the object pointer from *#R$783E.
  $717D,$02 There are #N$08 objects.
N $717F Find out if this object is on the screen.
@ $717F label=DrawObjects_Loop
  $717F,$09 Fetch the object's flags, its animation frame (in #REGd), and its
. position within the terrain section (in #REGe).
  $7188,$03 Jump to #R$71F3 if this object has been removed.
  $718B,$06 Work out the object's distance from the left-hand side of the
. screen.
  $7191,$02 Jump to #R$7198 if it isn't past the left-hand side.
  $7193,$05 It's past the left-hand side, but it can still be seen if it's fewer
. than #N$04 steps away. Jump to #R$719A.
N $7198 Check the right-hand side of the screen.
@ $7198 label=DrawObjects_TestRight
  $7198,$02 The object can be seen if the distance is less than #N$44.
N $719A The carry flag is set if any part of the object is on the screen.
@ $719A label=DrawObjects_TestVisible
  $719A,$02 Jump to #R$71F3 if the object can't be seen.
  $719C,$02 Stash the object counter and the object pointer on the stack.
  $719E,$07 Halve the distance to give the column in #REGe. Add the remainder to
. #N$90 to give the sprite frame in #REGb, so there's a different frame for each
. half column.
  $71A5,$04 Fetch the row byte, and store it in #REGl. Decrease the animation
. frame by one.
  $71A9,$02,b$01 Keep only bits 5-7.
  $71AB,$05 Use the other set of sprite frames if bit 7 is set (the object is
. facing the other way).
N $71B0 Find the type of the object, which sets how it looks and how it bounces.
@ $71B0 label=DrawObjects_SetType
  $71B0,$03 Store the object type in #REGc.
  $71B3,$04 Add the type to the sprite frame.
  $71B7,$06 Jump to #R$71D3 with #COLOUR$43 if this is object type #N$00.
  $71BD,$05 Jump to #R$71D3 with #COLOUR$42 if this is object type #N$02.
  $71C2,$05 Jump to #R$71DB with #COLOUR$45 if this is object type #N$01.
  $71C7,$01 Set #COLOUR$46 for the last type of object.
  $71C8,$05 Jump to #R$71DB if the animation frame is less than #N($06), and use
. it as the height.
  $71CD,$02,b$01 Keep only bits 0-1.
  $71CF,$04 Add #N$02 to this for the height, and jump to #R$71DB.
N $71D3 These objects rise and then fall again, so count back down for the
. second half of the animation.
@ $71D3 label=DrawObjects_SetHeight
  $71D3,$05 Jump to #R$71DB if the animation frame is less than #N($08), and use
. it as the height.
  $71D8,$03 Set the height to #N$0E minus the animation frame.
N $71DB #REGa now holds the height of the object above the ground, in half rows.
@ $71DB label=DrawObjects_AddHalfRow
  $71DB,$05 Add one to the height if the "half row" flag is set.
N $71E0 Each row is two half rows, so convert the height into whole rows.
@ $71E0 label=DrawObjects_HalveHeight
  $71E0,$06 Halve the height, and use the sprite for a half row if there's a
. remainder.
N $71E6 Draw the object at this height above its row.
@ $71E6 label=DrawObjects_Draw
  $71E6,$02 Store the height in #REGh, and load the row byte into #REGa.
  $71E8,$02,b$01 Keep only bits 0-3, which hold the row.
  $71EA,$02 Subtract the height, and store the result in #REGd.
  $71EC,$05 Call #R$76D7 to draw the object, and to check if the player has hit
. it.
  $71F1,$02 Restore the object pointer and the object counter from the stack.
N $71F3 Move on to the next object.
@ $71F3 label=DrawObjects_Next
  $71F3,$04 Loop back to #R$717F until all of the objects have been checked.
  $71F7,$01 Return.

u $71F8

c $7200 Initialise New Level
@ $7200 label=InitialiseNewLevel
D $7200 Moves to the next level, and places all of its objects at random.
  $7200,$03 Point #REGhl at #R$7820.
  $7203,$05 Jump to #R$720A if the current level is equal to #N$07. After level
. #N$07 the game just repeats this level.
N $7208 Increments both #R$7820 and #REGa as we use this as an offset for
. pointing to the level data.
  $7208,$01 Move to the next level.
  $7209,$01 Keep the level number in #REGa the same as this.
N $720A #TABLE(default,centre,centre)
. { =h Level | =h Data }
. { #N$00 | #R$E600 }
. { #N$01 | #R$E640 }
. { #N$02 | #R$E680 }
. { #N$03 | #R$E6C0 }
. { #N$04 | #R$E700 }
. { #N$05 | #R$E740 }
. { #N$06 | #R$E780 }
. { #N$07 | #R$E7C0 }
. TABLE#
N $720A Each level has #N$40 bytes of data, so multiply the level number by
. #N$40 to find it.
@ $720A label=InitialiseNewLevel_FindData
  $720A,$02 Rotate #REGa right two positions, which moves bits 0-1 of the level
. number into bits 6-7 and bit 2 into bit 0.
  $720C,$01 Keep a copy of this in #REGl.
  $720D,$02,b$01 Keep only bits 0-1, which are the high byte of the offset.
  $720F,$02 Add the high byte of #R$E600.
  $7211,$01 Store the high byte of the level data address in #REGh.
  $7212,$01 Fetch the copy of the rotated level number.
  $7213,$02,b$01 Keep only bits 6-7, which are the low byte of the offset.
  $7215,$01 Complete the level data address in #REGhl.
N $7216 Every section of the level gets its own copy of the same #N$08 objects.
  $7216,$02 Set a counter in #REGa of #N$0A sections.
  $7218,$01 No operation.
  $7219,$03 Point #REGde at the objects for the second section, #R$FA40.
@ $721C label=InitialiseNewLevel_CopyLoop
  $721C,$01 Stash the level data address on the stack.
  $721D,$05 Copy #N($0040,$04,$04) bytes of level data to the objects for this
. section.
  $7222,$01 Restore the level data address from the stack.
  $7223,$01 Decrease the section counter by one.
  $7224,$02 Jump back to #R$721C until every section has a copy.
N $7226 There aren't any objects in the very last section. An object is removed
. by setting bit 7 of its first byte, and the high byte of its own address
. always has this bit set.
  $7226,$03 Set a counter in #REGb of #N$08 objects.
  $7229,$01 Set the size of each object (#N$08 bytes).
  $722A,$01 Point #REGhl at the first object of the last section, with the
. object size in #REGde.
@ $722B label=InitialiseNewLevel_RemoveLastPageLoop
  $722B,$01 Remove the object.
  $722C,$01 Move to the next object.
  $722D,$02 Decrease the object counter by one and loop back to #R$722B until
. they've all been removed.
N $722F There aren't any objects in the first section either.
  $722F,$01 Set a counter in #REGb of #N$08 objects.
  $7230,$02 Point #REGhl at the first object of the first section, #R$FA00.
@ $7232 label=InitialiseNewLevel_RemoveFirstPageLoop
  $7232,$01 Remove the object.
  $7233,$01 Move to the next object.
  $7234,$02 Decrease the object counter by one and loop back to #R$7232 until
. they've all been removed.
N $7236 Remove every other object from the next two sections, so that the level
. starts more gently.
  $7236,$01 Set a counter in #REGb of #N$08 objects.
  $7237,$02 Skip two objects at a time (#N$10 bytes).
@ $7239 label=InitialiseNewLevel_RemoveStartLoop
  $7239,$01 Remove the object.
  $723A,$01 Skip over the next object.
  $723B,$02 Decrease the object counter by one and loop back to #R$7239 until
. they've all been removed.
N $723D Give each object a random position within its own section of the level.
  $723D,$01 Switch to the shadow registers.
  $723E,$03 Point #REGbc' at the level position of the first object to place,
. #R$FA40(#N$FA46).
  $7241,$01 Switch back to the normal registers.
  $7242,$03 Point #REGde at the second row of the second section, #R$9F20.
  $7245,$02 Set a counter in #REGb of #N$0A sections.
N $7247 Place all of the objects for this section.
@ $7247 label=InitialiseNewLevel_PageLoop
  $7247,$01 Stash the section counter on the stack.
  $7248,$02 Set a counter in #REGb of #N$08 objects.
N $724A Keep picking positions at random until one is suitable. The column has
. to be between #N$08 and #N$1E.
@ $724A label=InitialiseNewLevel_PlaceObjectLoop
  $724A,$03 Call #R$6400.
  $724D,$02,b$01 Keep only bits 0-4 to give a random column.
  $724F,$04 Jump back to #R$724A to try again if this is the last column
. (#N$1F).
  $7253,$04 Jump back to #R$724A to try again if this is one of the first #N$08
. columns.
  $7257,$01 Store the column in #REGl.
  $7258,$03 Call #R$6400.
  $725B,$02,b$01 Keep only bits 0-1 to give a random row.
  $725D,$01 Store the row in #REGh.
  $725E,$01 Add the start of the section, to point to this position in the
. level.
N $725F Check that the terrain here is suitable: either block #N($01), or blocks
. #N$2E to #N$31.
  $725F,$01 Fetch the terrain block.
  $7260,$01 Decrease this by one.
  $7261,$02 Jump to #R$726B if this is block #N$01.
  $7263,$04 Jump back to #R$724A to try again if this is block #N$32 or higher.
  $7267,$04 Jump back to #R$724A to try again if this is lower than block #N$2E.
N $726B This is somewhere an object can be placed, but check that there isn't
. one there already.
@ $726B label=InitialiseNewLevel_TestUsed
  $726B,$01 Stash the new position on the stack.
  $726C,$01 Switch to the shadow registers.
  $726D,$02 Point #REGhl' at the position of the first object in this section.
  $726F,$01 Restore the new position from the stack into #REGde'.
N $7270 Compare the new position to every object which has already been placed.
@ $7270 label=InitialiseNewLevel_TestUsedLoop
  $7270,$01 Fetch the low byte of this object's position.
  $7271,$03 Jump to #R$7284 if this object hasn't been placed yet.
  $7274,$01 Move to the high byte of the position.
  $7275,$03 Jump to #R$727E if the low bytes are different.
  $7278,$02 Compare the high bytes.
  $727A,$01 Switch back to the normal registers.
  $727B,$02 Jump back to #R$724A to try again if there's already an object here.
  $727D,$01 Switch to the shadow registers.
N $727E This object is somewhere else, so check the next one.
@ $727E label=InitialiseNewLevel_TestNextUsed
  $727E,$04 Move to the position of the next object.
  $7282,$02 Jump back to #R$7270.
N $7284 Nothing else is here, so place the object.
@ $7284 label=InitialiseNewLevel_StorePosition
  $7284,$03 Write the new position to the object.
  $7287,$01 Switch back to the normal registers.
  $7288,$02 Decrease the object counter by one and loop back to #R$724A until
. every object in this section has been placed.
N $728A Move on to the next section of the level, and its objects.
  $728A,$01 Switch to the shadow registers.
  $728B,$06 Point #REGbc' at the objects for the next section, by adding
. #N($0040,$04,$04).
  $7291,$01 Switch back to the normal registers.
  $7292,$04 Move right by #N$20 columns, to the next section of the level.
  $7296,$02 Jump to #R$729C if this is still in the same #N$05 rows of the level
. buffer.
  $7298,$04 Move down #N$05 rows.
N $729C This section is done.
@ $729C label=InitialiseNewLevel_NextPage
  $729C,$01 Restore the section counter from the stack.
  $729D,$02 Decrease the section counter by one and loop back to #R$7247 until
. every section is done.
  $729F,$03 Call #R$74DC.
N $72A2 Set where the ghostrider starts from. This is much further away in demo
. mode. See #R$E800.
  $72A2,$03 Set the ghostrider's starting position to #N($3280), for demo mode.
  $72A5,$07 Jump to #R$72AE if the game is in "demo mode" (the high-order byte
. of #R$782C contains #R$73B7(#N$73)).
  $72AC,$02 Change the starting position to #N($0B80), for a normal game.
N $72AE Set up the ghostrider.
@ $72AE label=InitialiseNewLevel_InDemoMode
  $72AE,$02 No operation.
  $72B0,$03 Write the starting position to *#R$7841.
  $72B3,$04 Write #N$00 to *#R$7840, as the race hasn't started yet.
  $72B7,$03 Jump to #R$7396.

u $72BA

c $72C3 Update Objects
@ $72C3 label=UpdateObjects
D $72C3 Moves the ghostrider if the race is on, then moves the objects in this
. part of the level.
  $72C3,$06 Jump to #R$72E2 if *#R$7840 is zero.
N $72C9 The race is on, so move the ghostrider. This only happens on every third
. call.
  $72C9,$04 Decrease *#R$7843 by one.
  $72CD,$02 Jump to #R$72E2 if it isn't time to move the ghostrider yet.
  $72CF,$02 Reset *#R$7843 to #N$03.
  $72D1,$07 Move the ghostrider one step closer to the finish, by decreasing
. *#R$7841 by one.
  $72D8,$04 Jump to #R$72E2 if the ghostrider isn't in the first section of the
. level yet.
  $72DC,$06 Call #R$77E0 if the ghostrider has reached the finish flag (#N$80).
N $72E2 Find the objects for the section of the level which is on the screen.
@ $72E2 label=UpdateObjects_FindPage
  $72E2,$03 Fetch *#R$7817.
  $72E5,$03 Fetch the row in the level buffer, less #N$99.
  $72E8,$02 Start #REGb one step before zero, as the loop always runs at least
. once.
N $72EA Each group of #N$05 rows holds #N$08 sections. With #N$08 objects of
. #N$08 bytes in each, this is #N$0200 bytes of objects.
@ $72EA label=UpdateObjects_FindPageLoop
  $72EA,$02 Add #N$02 to the high byte of the offset.
  $72EC,$02 Move back #N$05 rows.
  $72EE,$02 Jump back to #R$72EA until there are no rows left.
  $72F0,$01 Fetch the low byte of the screen position.
  $72F1,$02,b$01 Keep only bits 5-7, which are the section number.
  $72F3,$02 Double this for the low byte of the objects address, which leaves
. the top bit of the section number in the carry flag.
  $72F5,$02 Add this carry to the high byte of the offset. The low byte is added
. and then taken away again, so has no effect.
  $72F7,$03 Add the high byte of #R$FA00 to complete the objects address in
. #REGhl.
  $72FA,$03 Call #R$E84D. If the objects are frozen, then this returns straight
. to the caller of this routine.
  $72FD,$02 Set a counter in #REGb of #N$08 objects.
N $72FF Move each of the objects.
@ $72FF label=UpdateObjects_Loop
  $72FF,$02 Stash the object pointer and the object counter on the stack.
  $7301,$03 Call #R$709D.
  $7304,$02 Restore the object counter and the object pointer from the stack.
  $7306,$04 Move to the next object.
  $730A,$02 Decrease the object counter by one and loop back to #R$72FF until
. all the objects have been moved.
  $730C,$01 Return.

u $730D

c $7311 Draw Sprites
@ $7311 label=DrawSprites
D $7311 Draws the player, the objects, the ghostrider and the finish flag.
  $7311,$03 Call #R$6B2D.
N $7314 The crash effect at #R$775F starts from here, as it draws the player
. separately.
@ $7314 label=DrawSprites_Objects
  $7314,$03 Call #R$716E.
N $7317 Work out how far the screen is from the start of the level, in half
. columns. Each block of the level is #N$08 of these wide, and each section of
. #N$20 blocks is #N($0100,$04,$04).
  $7317,$03 Fetch *#R$7817.
  $731A,$05 Rotate the low byte left three positions, which multiplies the block
. column by #N$08 and moves the section number into bits 0-2.
  $731F,$02,b$01 Keep only the section number (bits 0-2).
  $7321,$01 Store the section number in #REGb.
  $7322,$01 Fetch the rotated low byte again.
  $7323,$02,b$01 Keep only the block column (bits 3-7).
  $7325,$01 Store this in #REGl.
  $7326,$05 Add *#R$7819, which is how far the screen has scrolled into this
. block.
  $732B,$01 Fetch the high byte of the screen position.
  $732C,$02 Start #REGh one step before zero, as the loop always runs at least
. once.
  $732E,$03 Every #N$05 rows of the level buffer hold #N$08 sections, which is
. #N$0800 half columns.
  $7331,$02 Subtract #N$99 to give the row in the level buffer, which is one
. step too high for the same reason.
@ $7333 label=DrawSprites_RowLoop
  $7333,$01 Add #N$0800 half columns.
  $7334,$02 Move back #N$05 rows.
  $7336,$02 Jump back to #R$7333 until there are no rows left.
  $7338,$03 Add the section number to the high byte of the distance.
  $733B,$01 Stash the distance on the stack.
N $733C Draw the ghostrider, if it's on the screen.
  $733C,$05 Subtract #N($0008,$04,$04) so that the ghostrider is still drawn
. while it's partly past the left-hand side of the screen.
  $7341,$01 Move the result into #REGde.
  $7342,$05 Subtract this from *#R$7841, to give the ghostrider's distance from
. there.
  $7347,$04 Jump to #R$736C if the ghostrider is nowhere near the screen.
  $734B,$05 Jump to #R$736C if the ghostrider is past the right-hand side of the
. screen.
  $7350,$02 Take the #N$08 half columns back off again.
  $7352,$02 Halve the distance to give the column. The remainder goes into the
. carry flag.
  $7354,$02 Set the ghostrider's colour to #COLOUR$44.
  $7356,$01 Store the column in #REGe.
  $7357,$02 Set the row to #N$0B.
  $7359,$02 Start with the ghostrider sprite (#N$00). This doesn't affect the
. carry flag.
  $735B,$02 Add the remainder, so there's a different frame for each half
. column.
  $735D,$03 Call #R$76D7.
N $7360 This never happens, as #R$76D7 has always cleared #R$7825 by now. The
. race is started by #R$76D7 instead.
  $7360,$07 Jump to #R$736C if *#R$7825 is not equal to #N$44.
  $7367,$05 Write #N$01 to *#R$7840.
N $736C The finish flag is only there during the race. It's #N$80 half columns
. from the start of the level.
@ $736C label=DrawSprites_FinishFlag
  $736C,$01 Restore the distance from the stack.
  $736D,$05 Return if the race hasn't started yet.
  $7372,$03 Return if the screen isn't in the first section of the level.
  $7375,$04 Return if the finish flag is past the left-hand side of the screen.
  $7379,$03 Subtract the distance from #N($80), to give the position of the
. finish flag on the screen.
  $737C,$05 No operation.
  $7381,$02 Set the colour of the finish flag to #COLOUR$47.
  $7383,$02 Set the row to #N$0B.
  $7385,$02 Halve the distance to give the column. The remainder goes into the
. carry flag.
  $7387,$01 Store the column in #REGe.
  $7388,$02 Start with the finish flag sprite (#N$40). This doesn't affect the
. carry flag.
  $738A,$02 Add the remainder, so there's a different frame for each half
. column.
  $738C,$03 Call #R$76D7.
  $738F,$01 Return.

u $7390

c $7396 Set Object Rows
@ $7396 label=SetObjectRows
D $7396 Works out the starting row on the screen for each object, from its
. position in the level.
  $7396,$03 Point #REGhl at the high byte of the first object's level
. position, #R$FA00(#N$FA47).
  $7399,$02 Set a counter in #REGb for #N$50 objects.
N $739B Work out the row for this object.
@ $739B label=SetObjectRows_Loop
  $739B,$01 Fetch the high byte of the object's level position.
  $739C,$02 Move back to the row byte.
N $739E The level is stored in groups of #N$05 rows, so find which of these rows
. the object is on. #N$01 to #N$04 are the second to the fifth rows, and #N$05
. is the top row.
  $739E,$02 Subtract #N($9A), which leaves #N$04 for the first row of the level.
@ $73A0 label=SetObjectRows_FindRowLoop
  $73A0,$04 Keep subtracting #N$05 until this goes below zero.
  $73A4,$02 Add #N($06), to give a number from #N$01 to #N$05.
  $73A6,$04 Jump to #R$73AF if this is the top row, as #R$7200 never places an
. object there.
N $73AA Each terrain block is #N$04 character rows tall.
  $73AA,$03 Multiply the row by #N($04), and subtract #N$01.
  $73AD,$02 Add this to the row byte.
N $73AF Move on to the next object.
@ $73AF label=SetObjectRows_Next
  $73AF,$04 Add #N($000A,$04,$04) to reach the high byte of the next object's
. level position.
  $73B3,$02 Decrease the object counter by one and loop back to #R$739B until
. every object is done.
  $73B5,$01 Return.

u $73B6

c $73B7 Demo Mode Input
@ $73B7 label=DemoModeInput
D $73B7 The input method for demo mode, which #R$6B48 jumps to.
N $73B7 In demo mode, we never let the game run out of fuel or lives.
  $73B7,$05 Write #N$04 to *#R$7839.
  $73BC,$06 Write #N$3400 to *#R$783C.
  $73C2,$03 Call #R$6828.
  $73C5,$03 Jump to #R$73D1 if no keys are being pressed.
  $73C8,$06 No operation.
N $73CE Any input jumps back to the start screen.
  $73CE,$03 Jump to #R$E81B.
N $73D1 Randomly send controls for the game. Up and down are picked at random,
. which chooses the route.
@ $73D1 label=DemoModeControls
  $73D1,$03 Call #R$6400.
  $73D4,$02,b$01 Keep only bits 2-3.
  $73D6,$02 Jump back to #R$73D1 if neither bit is set, so that the random
. number is either #N($04), #N$08 or #N$0C.
  $73D8,$02,b$01 Flip bits 2-3 so #N$04 becomes #N($08), #N$08 becomes #N$04 and
. #N$0C becomes #N$00.
N $73DA Left and right control the speed. The last byte of each terrain section
. holds the speed to aim for.
  $73DA,$03 Point #REGhl at the current terrain section, using *#R$7831.
  $73DD,$03 Move to the speed which demo mode aims for.
  $73E0,$01 Keep the up and down controls in #REGd.
  $73E1,$04 Compare the player's speed from *#R$7822 with the speed to aim for.
  $73E5,$02 Start with #N($00), for neither left nor right.
  $73E7,$02 Jump to #R$73EF if the player is already at this speed.
  $73E9,$02 Jump to #R$73ED if the player's speed is lower than this.
  $73EB,$02 Start with #N$03 instead.
N $73ED This gives #N$01 (right) if the speed is too low, or #N$02 (left) if
. it's too high.
@ $73ED label=DemoModeControls_FlipDirection
  $73ED,$02,b$01 Flip bit 0.
N $73EF Both of the choices have been made.
@ $73EF label=DemoModeControls_Return
  $73EF,$01 Add the up and down controls.
  $73F0,$01 Return.

u $73F1

c $73F2 Detect Collision
@ $73F2 label=DetectCollision
D $73F2 Checks if the sprite block which was just drawn overlaps the player, by
. comparing it to the pixels which were saved from beneath it. #R$7825 counts
. how many of the pixel lines overlap.
R $73F2 BC Points just past the #N$08 bytes of the sprite block
R $73F2 HL' Points just past the #N$07 bytes which were saved in #R$B200
  $73F2,$05 Return if an overlap has already been found.
N $73F7 Only every other pixel line of the background is used, so there are
. #N$04 lines to check.
  $73F7,$04 Point #REGhl at the start of the sprite block, #N$08 bytes before
. #REGbc.
  $73FB,$01 Switch to the shadow registers.
  $73FC,$07 Move #REGhl' back #N$07 bytes, to the first saved line of
. background.
  $7403,$03 Set a counter in #REGd' of #N$04 lines, and start the count of
. overlapping lines in #REGe' at zero.
N $7406 Remove the sprite's pixels from the background. If this changes the
. background then they overlap.
@ $7406 label=DetectCollision_Loop
  $7406,$01 Fetch this line of the background.
  $7407,$01 Switch back to the normal registers.
  $7408,$02 Clear every pixel which is also set in this line of the sprite.
  $740A,$02 Move down two lines of the sprite.
  $740C,$01 Switch to the shadow registers.
  $740D,$03 Jump to #R$7411 if the background is still the same.
  $7410,$01 Add one to the count of overlapping lines.
N $7411 Move on to the next line.
@ $7411 label=DetectCollision_Next
  $7411,$01 Move to the next line of the background.
  $7412,$03 Jump back to #R$7406 until all of the lines have been checked.
  $7415,$03 Skip the attribute and its address, which puts #REGhl' back where it
. started.
  $7418,$04 Write the count of overlapping lines to *#R$7825.
  $741C,$01 Switch back to the normal registers.
  $741D,$01 Return.

u $741E

c $7420 Update Score Display
@ $7420 label=UpdateScoreDisplay
D $7420 Prints the score on the panel if it has changed.
  $7420,$03 Fetch the score from *#R$7844.
  $7423,$04 Fetch the last score which was printed from *#R$7846.
  $7427,$04 Return if the player's score hasn't changed since it was last
. printed.
  $742B,$01 Restore the original score, as the comparison subtracted from it.
N $742C #R$75AA starts from here, to print the score even if it hasn't changed.
@ $742C label=ForceScoreUpdate
  $742C,$03 Update the stored *#R$7846 value.
  $742F,$01 Switch to the shadow registers.
  $7430,$03 Point #REGde' at #N$51C6 (screen buffer), for the score display.
  $7433,$01 Switch back to the normal registers.
N $7434 The high score is printed by starting from here, with its own screen
. position in #REGde'.
@ $7434 label=ConvertScoreToDigits
  $7434,$03 Point #REGde at #R$784B.
N $7437 Convert the binary score to decimal using the repeated subtraction
. method.
N $7437 Calculate the tens of thousands digit. This takes off 10,224 instead of
. 10,000, which is probably a mistake (#N$D810 instead of #N$D8F0). From 10,224
. the score prints too low, by 224 for each time this is taken off. If 10,000 to
. 10,223 is left over then the thousands digit is 10, which prints as ":".
  $7437,$03 Set #REGbc to -10,224.
  $743A,$02 Set the digit counter in #REGa to -01.
@ $743C label=ExtractTenThousands_Loop
  $743C,$01 Increment the digit counter by one.
  $743D,$01 Subtract 10,224 from the score.
  $743E,$02 Jump back to #R$743C if the result is still positive.
  $7440,$02 Restore the valid remainder.
  $7442,$01 Store the count to the score buffer in *#REGde.
  $7443,$01 Move to the next score digit position.
N $7444 Calculate the thousands digit.
  $7444,$03 Set #REGbc to -1,000.
  $7447,$02 Set the digit counter in #REGa to -01.
@ $7449 label=ExtractThousands_Loop
  $7449,$01 Increment the digit counter by one.
  $744A,$01 Subtract 1,000 from the score remainder.
  $744B,$02 Jump back to #R$7449 if the result is still positive.
  $744D,$02 Restore the valid remainder.
  $744F,$01 Store the count to the score buffer in *#REGde.
  $7450,$01 Move to the next score digit position.
N $7451 Calculate the hundreds digit.
  $7451,$03 Set #REGbc to -100.
  $7454,$02 Set the digit counter in #REGa to -01.
@ $7456 label=ExtractHundreds_Loop
  $7456,$01 Increment the digit counter by one.
  $7457,$01 Subtract 100 from the score remainder.
  $7458,$02 Jump back to #R$7456 if the result is still positive.
  $745A,$02 Restore the valid remainder.
  $745C,$01 Store the count to the score buffer in *#REGde.
  $745D,$01 Move to the next score digit position.
N $745E Calculate the tens digit.
  $745E,$02 Set #REGbc to -10. Only the low byte needs to change.
  $7460,$02 Set the digit counter in #REGa to -01.
@ $7462 label=ExtractTens_Loop
  $7462,$01 Increment the digit counter by one.
  $7463,$01 Subtract 10 from the score remainder.
  $7464,$02 Jump back to #R$7462 if the result is still positive.
  $7466,$01 Store the count to the score buffer in *#REGde.
  $7467,$01 Move to the next score digit position.
N $7468 Store the units digit.
  $7468,$03 The last subtraction went below zero, so add 10 to get the units
. back.
  $746B,$01 Store the result to the score buffer in *#REGde.
N $746C Print the five digits.
  $746C,$01 Switch to the shadow registers.
  $746D,$03 Point #REGbc' at #R$784B.
N $7470 Work out the ZX Spectrum ROM location of the number UDG, e.g. "1" would
. be #SKOOLKID$3D00,$3D89(#N$3D89).
N $7470 This calculation avoids the whitespace at the top and bottom of the ROM
. UDG; in the code below you'll see it only copies six bytes/ lines.
@ $7470 label=PrintScoreDigit_Loop
  $7470,$01 Fetch the score digit value.
  $7471,$08 Point #REGhl' at the second line of this digit, which is #N$3D81 +
. (digit * #N$08).
N $7479 Print the digit, one pixel line at a time.
  $7479,$16 Copy #N$06 lines of the digit from the font to the screen buffer.
  $748F,$02 Move back up to the first line of the digit.
  $7491,$01 Move right one character block in the screen buffer, ready to print
. the next number.
  $7492,$01 Move to the next digit in the score display buffer.
  $7493,$04 Jump back to #R$7470 until all the digits have been printed.
  $7497,$01 Switch back to the normal registers.
  $7498,$01 Return.

u $7499

c $749C Clear Screen
@ $749C label=ClearScreen
D $749C Clears both the screen and the attributes.
  $749C,$03 Point #REGhl at #N$4000 (screen buffer).
  $749F,$01 Write #N$00 to the first byte. The low byte of the address is used
. for this, as it's already zero.
N $74A0 Copy each byte to the next one along, so that the zero spreads through
. the whole screen. This copies one byte more than it needs to, so it also
. clears the first byte after the attribute buffer.
  $74A0,$03 Set a counter in #REGbc of #N$1B00 bytes.
  $74A3,$03 Point #REGde at the byte after #REGhl.
  $74A6,$02 Clear the screen and attribute buffers.
  $74A8,$01 Return.

u $74A9

c $74AA Print Graphic
@ $74AA label=PrintGraphic
R $74AA L The low-order byte to point to a UDG address
N $74AA Set the high-order byte value for the UDG address.
  $74AA,$02 Set #REGh to #N$78.
  $74AC,$02 Jump to #R$74B5.

c $74AE Print Letter
@ $74AE label=PrintLetter
D $74AE Prints one character, and moves the screen position right by one column.
. This always switches back to the normal registers when it finishes.
R $74AE A Character to print
R $74AE DE' Screen buffer address to print to
  $74AE,$01 Switch to the shadow registers.
  $74AF,$06 Point #REGhl' at the character in the ZX Spectrum ROM font, which is
. #N$3C00 + (character * #N$08).
N $74B5 #R$74AA joins here, to print one of the game's own graphics instead.
@ $74B5 label=PrintUDG
  $74B5,$02 Set a counter in #REGb' of #N$08 pixel lines.
  $74B7,$01 Keep a copy of the high byte of the screen position in #REGc'.
@ $74B8 label=PrintUDGG_Loop
  $74B8,$02 Copy this line of the character to the screen buffer.
  $74BA,$01 Move to the next line of the character.
  $74BB,$01 Move down one pixel line on the screen.
  $74BC,$02 Decrease the line counter by one and loop back to #R$74B8 until the
. whole character has been printed.
  $74BE,$01 Move back up to the top pixel line.
  $74BF,$01 Move right one column.
  $74C0,$01 Switch back to the normal registers.
  $74C1,$01 Return.

u $74C2

c $74C3 Print Footer Colour String
@ $74C3 label=PrintFooterColourString
D $74C3 Prints a message in the footer, which is the bottom row of the screen,
. using the given colour. Every message is #N$20 characters long.
R $74C3 A Attribute
R $74C3 HL Address of the string
E $74C3 Continue on to #R$74D3.
N $74C3 Colour in the footer.
  $74C3,$02 Set a counter in #REGb of #N$20 columns.
  $74C5,$03 Point #REGde at #N$5AE0 (attribute buffer).
@ $74C8 label=PrintColourString_Loop
  $74C8,$01 Write the attribute to the attribute buffer.
  $74C9,$01 Move right one column.
  $74CA,$02 Decrease the column counter by one and loop back to #R$74C8 until
. the whole row is done.
N $74CC Now set up for printing the message.
  $74CC,$02 Set a counter in #REGb of #N$20 characters.
  $74CE,$01 Switch to the shadow registers.
  $74CF,$03 Point #REGde' at #N$50E0 (screen buffer).
  $74D2,$01 Switch back to the normal registers.

c $74D3 Print Loop
@ $74D3 label=Print_Loop
D $74D3 Prints a string of characters.
R $74D3 B Number of characters to print
R $74D3 HL Address of the string
R $74D3 DE' Screen buffer address to print to
R $74D3 O:HL Address just past the end of the string
  $74D3,$01 Fetch a character from the string.
  $74D4,$03 Call #R$74AE.
  $74D7,$01 Move to the next character of the string.
  $74D8,$02 Decrease the character counter by one and loop back to #R$74D3 until
. the whole string has been printed.
  $74DA,$01 Return.

u $74DB

c $74DC Print Level Name
@ $74DC label=PrintLevelName
D $74DC Prints the name of the current level.
N $74DC #UDGTABLE(default,centre) { #PUSHS #SIM(start=$75AA,stop=$7638)#SIM(start=$74DC,stop=$7518) #SCR$02(game) #POPS } UDGTABLE#
N $74DC Each level name uses #N$1C bytes, so point #REGhl at
. #R$BBA0+(level*#N$1C). This is worked out as #N$04+#N$08+#N$10 times the level
. number.
N $74DC #TABLE(default,centre,centre,centre,centre)
. { =h Level | =h Address | =h Attribute | =h Name }
. #FOR$00,$07,(n,{ #Nn | #R($BBA0+n*$1C)(#N($BBA0+n*$1C)) |
. #COLOUR(#PEEK($BBA0+n*$1C)) | #HTML(#STR($BBA1+n*$1C,$04,$09)<br
. />#STR($BBAA+n*$1C,$04,$09)<br />#STR($BBB3+n*$1C,$04,$09)) }, )
. TABLE#
  $74DC,$03 Fetch the current level from *#R$7820.
  $74DF,$03 Store the level * #N$04 in #REGl.
  $74E2,$02 Store the level * #N$08 in #REGh.
  $74E4,$06 Add both of these to the level * #N$10 and the low byte of #R$BBA0,
. to complete the low byte in #REGl.
  $74EA,$05 Set #REGh to the high byte of #R$BBA0, adding one if the low byte
. went past #N$FF.
N $74EF Colour the space for the name on the panel. It has three lines, which
. are each #N$09 characters long.
  $74EF,$03 Point #REGde at #N$5A57 (attribute buffer).
  $74F2,$02 Set a counter in #REGc for #N$03 lines.
@ $74F4 label=LevelName_ColourLineLoop
  $74F4,$01 Fetch the attribute, which is the first byte of the level name.
  $74F5,$02 Set a counter in #REGb for #N$09 characters.
@ $74F7 label=LevelName_ColourLoop
  $74F7,$01 Write the attribute to the attribute buffer.
  $74F8,$01 Move on to the next column.
  $74F9,$02 Decrease the character counter by one and loop back to #R$74F7 until
. this line is done.
  $74FB,$04 Move down one line, and back to the first column
. (#N$09+#N$17=#N$20).
  $74FF,$03 Jump back to #R$74F4 until all three lines are done.
N $7502 Print the name.
  $7502,$01 Move past the attribute, to the first character of the name.
  $7503,$01 Switch to the shadow registers.
  $7504,$03 Point #REGde' at #N$5057 (screen buffer).
  $7507,$01 Switch back to the normal registers.
  $7508,$02 Set a counter in #REGc for #N$03 lines.
@ $750A label=PrintLevelName_Loop
  $750A,$02 Set a counter in #REGb for #N$09 characters.
  $750C,$03 Call #R$74D3.
N $750F Move down one line, and back to the first column (#N$09+#N$17=#N$20).
  $750F,$01 Switch to the shadow registers.
  $7510,$04 Add #N$17 to the low byte of the screen position.
  $7514,$01 Switch back to the normal registers.
  $7515,$03 Jump back to #R$750A until all three lines have been printed.
  $7518,$01 Return.

u $7519

c $751A Handler: Hump Jump
@ $751A label=Handler_HumpJump
D $751A Gives the player points for jumping over a hump. The points depend on
. which terrain block the hump is part of.
. #TABLE(default,centre,centre)
. { =h Terrain Block | =h Points }
. { #N($26) or #N$27 | #N($0011,$04,$04) }
. { #N$36 | #N($0001,$04,$04) }
. { #N($47) or #N$48 | #N($0008,$04,$04) }
. TABLE#
  $751A,$03 Fetch the player's level position from *#R$782E.
  $751D,$03 Start with #N($0011,$04,$04) points.
  $7520,$01 Fetch the terrain block that the player is on.
  $7521,$04 Jump to #R$752D if this is lower than block #N$28.
  $7525,$02 Compare the terrain block with #N$46.
  $7527,$02 Change this to #N($0008,$04,$04) points. This doesn't affect the
. flags.
  $7529,$02 Jump to #R$752D if this is block #N$46 or higher.
  $752B,$02 Change this to #N($0001,$04,$04) points.
N $752D Award the points.
@ $752D label=HumpJumpAwardScore
  $752D,$07 Add the points to *#R$7844.
  $7534,$01 Return.

c $7535 Print "Demo Mode"
@ $7535 label=PrintDemoMode
D $7535 Shows the demo mode message in the footer, or clears the footer if this
. is a normal game. See #R$E800.
  $7535,$07 Jump to #R$7544 if the game is not in "demo mode" (the high-order
. byte of #R$782C does not contain #R$73B7(#N$73)).
N $753C Print the "#STR($BA66,$03,$20)" messaging in the footer.
N $753C #HTML(#FONT$3D00,attr=$82,chars=0(DEMO MODE-PRESS A KEY TO
. PLAY)(demo-mode))
  $753C,$02 Set #REGa to #COLOUR$82.
  $753E,$03 Point #REGhl at #R$BA66.
  $7541,$03 Jump to #R$74C3.
N $7544 This is a normal game, so hide whatever is in the footer by setting its
. attributes to #COLOUR$00.
@ $7544 label=NotDemoMode
  $7544,$03 Point #REGhl at #N$5AE0 (attribute buffer).
  $7547,$02 Set a counter in #REGb of #N$20 columns.
@ $7549 label=NotDemoMode_Loop
  $7549,$02 Write #COLOUR$00 to the attribute buffer.
  $754B,$01 Move right one column.
  $754C,$02 Decrease the column counter by one and loop back to #R$7549 until
. the whole row is done.
  $754E,$01 Return.

c $754F Initialise New Game
@ $754F label=InitialiseNewGame
D $754F Shows if this is demo mode, then takes a life and prints the bikes for
. the ones which are left.
  $754F,$03 Call #R$7535.
N $7552 "Spend" a life to continue, or move to Game Over. This is also called on
. its own, to take a life after a crash.
N $7552 See #POKE(infinite_lives,Infinite Lives).
@ $7552 label=SpendLife
  $7552,$04 Decrease *#R$7839 by one.
N $7556 Work out how many of the player's #N$04 bikes have been used up.
  $7556,$01 Fetch the lives which are left.
  $7557,$02 Set #REGa to the maximum number of bikes, #N$04.
  $7559,$01 Switch to the shadow registers.
  $755A,$03 Point #REGde' at #N$50CB (screen buffer).
  $755D,$01 Switch back to the normal registers.
  $755E,$01 Take away the lives which are left.
  $755F,$02 Jump to #R$756B if there aren't any bikes to blank out.
N $7561 Blank out the bikes which have been used up. Each one is two characters
. wide.
  $7561,$02 Set a counter in #REGb of #N$02 characters for each bike.
@ $7563 label=PrintBlank_Loop
  $7563,$01 Switch to the shadow registers.
  $7564,$02 Point #REGhl' at #R$7864. #R$74AA sets the high byte.
  $7566,$03 Call #R$74AA.
  $7569,$02 Decrease the character counter by one and loop back to #R$7563 until
. they've all been blanked out.
N $756B It's game over if there aren't any lives left.
@ $756B label=TestGameOver
  $756B,$04 Jump to #R$757E if the player has no lives left.
N $756F Display the bike graphic for each remaining life.
  $756F,$01 Set a counter in #REGb to the number of lives.
@ $7570 label=PrintLives
  $7570,$01 Switch to the shadow registers.
  $7571,$02 Point #REGhl' at #R$789C.
N $7573 Print the left side of the bike graphic. #R$74AA always switches back to
. the normal registers when it finishes.
  $7573,$03 Call #R$74AA.
  $7576,$01 Switch to the shadow registers again.
N $7577 Print the right side of the bike graphic.
  $7577,$03 Call #R$74AA.
  $757A,$02 Decrease the lives counter by one and loop back to #R$7570 until all
. of the bikes have been printed.
  $757C,$01 Return.

u $757D

c $757E Game Over
@ $757E label=GameOver
D $757E Updates the high score, then waits for a key before going back to the
. start screen.
  $757E,$03 Call #R$7420.
N $7581 Has the player beaten the high score?
  $7581,$03 Fetch the high score from *#R$7848.
  $7584,$04 Fetch the player's score from *#R$7846.
  $7588,$05 Jump to #R$7599 if the player's score isn't higher than the high
. score.
N $758D This is a new high score!
  $758D,$01 Swap the player's score into #REGhl.
  $758E,$03 Write it to *#R$7848.
  $7591,$01 Switch to the shadow registers.
  $7592,$03 Point #REGde' at #N$51DB (screen buffer).
  $7595,$01 Switch back to the normal registers.
  $7596,$03 Call #R$7434.
N $7599 Print the "#STR($BA46,$03,$20)" messaging in the footer.
N $7599 #HTML(#FONT$3D00,attr=$84,chars=0(GAME OVER-PRESS KEY TO TRY
. AGAIN)(game-over))
@ $7599 label=Print_GameOver
  $7599,$02 Set #REGa to #COLOUR$84.
  $759B,$03 Point #REGhl at #R$BA46.
  $759E,$03 Call #R$74C3.
N $75A1 Wait for the player to press a key.
@ $75A1 label=GameOver_Input
  $75A1,$03 Call #R$6828.
  $75A4,$03 Jump to #R$75A1 until any key is pressed.
  $75A7,$03 Jump to #R$E81B.

c $75AA Print Game Display
@ $75AA label=PrintGameDisplay
D $75AA Draws the ground, the status panel and the text around it.
N $75AA #UDGTABLE(default,centre) { #PUSHS #SIM(start=$75AA,stop=$7638) #SCR$02(game-display) #POPS } UDGTABLE#
  $75AA,$03 Call #R$749C.
  $75AD,$05 Write #N$05 to *#R$7839.
N $75B2 Set the attributes for the "ground". #REGl is already #N$00 after
. clearing the screen.
  $75B2,$02 Point #REGhl at #N$5A00 (attribute buffer).
  $75B4,$02 Set a counter in #REGb of #N$40 columns (two full rows).
@ $75B6 label=GameDisplay_GreenBarLoop
  $75B6,$02 Write #COLOUR$04 to the attribute buffer.
  $75B8,$01 Move to the next column.
  $75B9,$02 Decrease the column counter by one and loop back to #R$75B6 until
. both rows are done.
N $75BB Draw the "ground". This is a dotted pattern on every other pixel line.
  $75BB,$02 Set a counter in #REGc of #N$04 pixel lines.
  $75BD,$03 Point #REGhl at #N$5000 (screen buffer).
@ $75C0 label=DrawGround_Loop
  $75C0,$02 Set a counter in #REGb of #N$40 columns (two full rows).
@ $75C2 label=DrawGround_WriteLoop
  $75C2,$02 Write the dotted pattern (#N$55) to the screen buffer.
  $75C4,$01 Move to the next column.
  $75C5,$02 Decrease the column counter by one and loop back to #R$75C2 until
. both rows are done.
  $75C7,$02 Move down two pixel lines.
  $75C9,$02 Move back to the first column.
  $75CB,$01 Decrease the line counter by one.
  $75CC,$02 Jump back to #R$75C0 until all the lines are drawn.
N $75CE Set the attributes for the "MPH, FUEL, RPM" text.
  $75CE,$02 Set a counter in #REGc of #N$03 rows.
  $75D0,$03 Point #REGhl at #N$5A41 (attribute buffer).
@ $75D3 label=GameDisplay_StatsColourRowLoop
  $75D3,$02 Set a counter in #REGb of #N$04 columns.
@ $75D5 label=GameDisplay_StatsColourLoop
  $75D5,$02 Write #COLOUR$07 to the attribute buffer.
  $75D7,$01 Move to the next column.
  $75D8,$02 Decrease the column counter by one and loop back to #R$75D5 until
. the text is coloured in.
  $75DA,$04 Move to the start of the text on the next row.
  $75DE,$01 Decrease the row counter by one.
  $75DF,$02 Jump back to #R$75D3 until all three rows are done.
N $75E1 Set the attributes for the row which shows the scores.
  $75E1,$02 Point #REGhl at #N$5AC0 (attribute buffer).
  $75E3,$02 Set a counter in #REGb of #N$20 columns.
@ $75E5 label=GameDisplay_ScoreColourLoop
  $75E5,$02 Write #COLOUR$07 to the attribute buffer.
  $75E7,$01 Move to the next column.
  $75E8,$02 Decrease the column counter by one and loop back to #R$75E5 until
. the whole row is done.
N $75EA Handles printing "MPH, FUEL, RPM" (bike stats) to the display.
  $75EA,$02 Set a counter in #REGc of #N$03 strings.
  $75EC,$03 Point #REGhl at the text, #R$C3E0.
  $75EF,$01 Switch to the shadow registers.
  $75F0,$03 Point #REGde' at #N$5041 (screen buffer).
  $75F3,$01 Switch back to the normal registers.
N $75F4 Print one of the strings.
@ $75F4 label=GameDisplay_StatsLoop
  $75F4,$02 Set a counter in #REGb of #N$04 characters.
  $75F6,$03 Call #R$74D3.
N $75F9 At the end of each string there are two more bytes, for one row of the
. arrows above "TARGET": the up arrow's head, the shared middle, then the down
. arrow's head. All three rows are printed, but #R$6B4C only lights the middle
. and one of the heads.
  $75F9,$01 Fetch the low byte of the address for the left side of the arrow.
  $75FA,$01 Switch to the shadow registers.
  $75FB,$01 Store this in #REGl'.
  $75FC,$04 Move right #N$0E columns, to where the arrow goes.
  $7600,$03 Call #R$74AA, which also switches back to the normal registers.
  $7603,$01 Move to the byte for the right side of the arrow. This isn't used,
. as its graphic always follows on from the left side.
  $7604,$01 Switch to the shadow registers.
  $7605,$03 Call #R$74AA.
  $7608,$01 Move to the next string.
  $7609,$01 Switch to the shadow registers.
  $760A,$04 Move to the start of the next row of text.
  $760E,$01 Switch back to the normal registers.
  $760F,$01 Decrease the string counter by one.
  $7610,$02 Jump back to #R$75F4 until all three strings have been printed.
N $7612 Print "#STR($C3F2,$04,$06)" below the panel.
  $7612,$01 Switch to the shadow registers.
  $7613,$02 Point #REGde' at #N$50C0 (screen buffer).
  $7615,$01 Switch back to the normal registers.
  $7616,$02 Set a counter in #REGb of #N$06 characters.
  $7618,$03 Call #R$74D3.
N $761B Print "#STR($C3F8,$04,$07)" on the same row.
  $761B,$01 Switch to the shadow registers.
  $761C,$02 Point #REGde' at #N$50D4 (screen buffer).
  $761E,$01 Switch back to the normal registers.
  $761F,$02 Set a counter in #REGb of #N$07 characters.
  $7621,$03 Call #R$74D3.
N $7624 Print the scores. The high score is shown as the target.
  $7624,$06 Write #N($0000,$04,$04) to *#R$7844.
  $762A,$03 Call #R$742C.
  $762D,$03 Fetch the high score from *#R$7848.
  $7630,$01 Switch to the shadow registers.
  $7631,$03 Point #REGde' at #N$51DB (screen buffer).
  $7634,$01 Switch back to the normal registers.
  $7635,$03 Call #R$7434.
  $7638,$03 Jump to #R$754F.

u $763B

c $763C Handler: Fuel
@ $763C label=Handler_Fuel
D $763C Uses up the player's fuel, updates the fuel gauge, and ends the player's
. turn when the tank is empty.
  $763C,$03 Call #R$7420.
  $763F,$03 Fetch the fuel level from *#R$783C.
  $7642,$05 Jump to #R$769A if the tank isn't empty (the fuel level goes
. negative when it is).
N $7647 The tank is empty, but only stop the player once they're somewhere
. suitable: either block #N($01), or blocks #N$2E to #N$31. Until then, #R$EBF3
. waits for the next frame and jumps to the game loop, so these calls never
. return.
  $7647,$03 Fetch the player's level position from *#R$782E.
  $764A,$01 Fetch the terrain block which the player is on.
  $764B,$03 Jump to #R$765C if this is block #N$01.
  $764E,$05 Call #R$EBF3 if this is block #N$32 or higher.
  $7653,$05 Call #R$EBF3 if this is lower than block #N$2E.
  $7658,$04 No operation.
N $765C Start the "Out Of Fuel" sequence.
@ $765C label=TriggerOutOfFuel
  $765C,$03 Call #R$68AD.
N $765F Show the player stopped, facing the way they were moving.
  $765F,$03 Fetch the player's speed from *#R$7822.
  $7662,$02 Check the direction bit.
  $7664,$02 Set #REGa to sprite ID #N($87), for facing right.
  $7666,$02 Jump to #R$766A if the player is moving right.
  $7668,$02 Change this to sprite ID #N($C7), for facing left.
N $766A Draw the player.
@ $766A label=SetWheelieSprite
  $766A,$03 Write the sprite ID to *#R$7834.
  $766D,$03 Call #R$6B2D.
N $7670 Print the "#STR($BA86,$03,$20)" messaging in the footer.
N $7670 #HTML(#FONT$3D00,attr=$A9,chars=0(OUT OF FUEL)(out-of-fuel))
  $7670,$02 Set #REGa to #COLOUR$A9.
  $7672,$03 Point #REGhl at #R$BA86.
  $7675,$03 Call #R$74C3.
N $7678 Play the "out of fuel" audio.
N $7678 #HTML(#AUDIO0(out-of-fuel.wav)(#INCLUDE(OutOfFuel)))
  $7678,$02 Set a counter in #REGd of #N$10 notes.
  $767A,$02 Set the pitch of the first note in #REGc to #N$01.
N $767C Play one note. The pitch is a delay, so each note is lower than the
. last.
@ $767C label=PlayFuelSound_OuterLoop
  $767C,$03 Set a counter in #REGhl of #N$1E00 speaker flips.
  $767F,$01 Start the speaker value with the pitch, so that the border colour
. changes with each note too.
@ $7680 label=PlayFuelSound_ToneLoop
  $7680,$01 Set the delay counter in #REGb to the pitch.
  $7681,$02 Send #REGa to the speaker and border (port #N$FE).
  $7683,$02,b$01 Flip the speaker bit (bit 4) for next time.
@ $7685 label=PlayFuelSound_InnerDelayLoop
  $7685,$02 Count the delay down to zero.
  $7687,$03 Jump back to #R$7680 until the low byte of the flip counter is zero.
  $768A,$03 Jump back to #R$7680 until the high byte of the flip counter is
. zero.
  $768D,$01 Make the delay longer, for a lower note.
  $768E,$03 Jump back to #R$767C until all of the notes have been played.
N $7691 Fill up the tank, and put the player back on the bike.
  $7691,$06 Write #N$3400 to *#R$783C.
  $7697,$03 Jump to #R$7161.
N $769A There's still some fuel left, so use some of it up. The faster the
. player is moving, the more they use.
@ $769A label=ProcessFuelConsumption
  $769A,$03 Fetch the player's speed from *#R$7822.
  $769D,$02 Check the direction bit.
  $769F,$02 Jump to #R$76A2 if the player is moving right.
N $76A1 The player is moving left.
  $76A1,$01 Flip the speed, so that a higher number is always faster.
N $76A2 This uses from #N$01 to #N$0C units of fuel.
@ $76A2 label=CalculateFuelConsumption
  $76A2,$07 Set #REGde to the fuel to use, which is (speed - #N$7E) / #N$02.
  $76A9,$03 Take this away from the fuel level.
N $76AC See #POKE(infinite_fuel,Infinite Fuel).
  $76AC,$03 Write the new fuel level back to *#R$783C.
  $76AF,$02 Jump to #R$76D0 if the tank is now empty (the fuel level went
. negative).
N $76B1 Update the fuel gauge. The high byte of the fuel level / #N$04 is how
. much of the gauge to fill in.
  $76B1,$01 Fetch the high byte of the fuel level.
  $76B2,$04 Divide it by #N$04.
  $76B6,$04 Take this away from #N($F3), for the low byte of the attributes to
. copy.
  $76BA,$02 Point #REGhl at this position in #R$BAE6.
  $76BC,$03 Point #REGde at the fuel gauge, #N$5A65 (attribute buffer).
  $76BF,$03 Call #R$6893.
N $76C2 Play the engine sound for the rest of this frame. When the tank is
. nearly empty (lower than #N$0400), the sound cuts in and out for every #N$40
. units of fuel. #R$6D50 never returns, as it jumps to the game loop on the next
. frame.
  $76C2,$03 Fetch the fuel level from *#R$783C.
  $76C5,$06 Call #R$6D50 if the fuel level is #N$0400 or higher.
  $76CB,$05 Call #R$6D50 if bit 6 of the fuel level is set.
N $76D0 Stay silent for this frame.
@ $76D0 label=Handler_Fuel_Finish
  $76D0,$03 Jump to #R$EBF3.

u $76D3

c $76D7 Handler: Objects
@ $76D7 label=Handler_Objects
D $76D7 Draws an object, the ghostrider or the finish flag, and then checks if
. the player has hit it. The colour it was drawn with decides what happens next.
N $76D7 #TABLE(default,centre,centre)
. { =h Colour | =h Result }
. { #N($42), #N$43 or #N$46 | The player crashes }
. { #N$44 | The ghostrider, which starts the race }
. { #N$45 | The object is removed, for #N($0032,$04,$04) points }
. { #N$47 | The finish flag, which completes the level }
. TABLE#
  $76D7,$03 Call #R$692C.
  $76DA,$05 Return if the player hasn't hit this (*#R$7825 is zero).
  $76DF,$04 Write #N$00 to *#R$7825.
  $76E3,$05 Return if the player is already crashing (*#R$782A is not zero).
N $76E8 #R$692C leaves the colour in the shadow registers.
  $76E8,$01 Switch to the shadow registers.
  $76E9,$01 Fetch the colour of the object.
  $76EA,$01 Switch back to the normal registers.
  $76EB,$04 Jump to #R$7744 if the colour is lower than #N$44.
  $76EF,$02 Jump to #R$7729 if this isn't the ghostrider (#N$44).
N $76F1 The player has hit the ghostrider. The first time starts the race, but
. hitting it again during the race is a crash.
  $76F1,$08 Jump to #R$EC2A if *#R$7840 is not zero.
  $76F9,$02 Set the race flag.
  $76FB,$03 Call #R$EC0F.
  $76FE,$01 No operation.
  $76FF,$0A Add #N$01F4 to *#R$7844.
N $7709 Print the "#STR($BAA6,$03,$20)" messaging in the footer.
N $7709 #HTML(#FONT$3D00,attr=$96,chars=0(THE RACE IS ON!)(race-is-on))
  $7709,$02 Set #REGa to #COLOUR$96.
  $770B,$03 Point #REGhl at #R$BAA6.
  $770E,$03 Call #R$74C3.
N $7711 Play the "the race is on" audio.
N $7711 #HTML(#AUDIO0(race-is-on.wav)(#INCLUDE(RaceIsOn)))
  $7711,$03 Call #R$EC63.
N $7714 The melody is over, so clear the footer and start the race.
  $7714,$03 Call #R$7535.
  $7717,$04 Write #N$00 to *#R$7824.
  $771B,$04 Write #N$01 to *#R$781A.
  $771F,$06 Write #N$0B6E to *#R$7841, which is where the ghostrider starts the
. race from.
  $7725,$01 No operation.
  $7726,$03 Call #R$6D49. This never returns, as it jumps to the game loop on
. the next frame.
N $7729 This isn't the ghostrider, so check for an object which gives points.
@ $7729 label=HitObject
  $7729,$04 Jump to #R$7742 if the colour is #N$46 or higher.
  $772D,$0A Add #N($0032,$04,$04) to *#R$7844.
N $7737 Remove the object. #R$716E stashed a pointer to it, just before the
. return address.
  $7737,$02 Restore the return address and the object pointer from the stack.
  $7739,$02 Stash the object pointer and the return address back on the stack.
  $773B,$04 Move back #N$06 bytes, to the start of the object.
  $773F,$02 Mark the object as removed.
  $7741,$01 Return.
N $7742 This is either the finish flag, or something which makes the player
. crash.
@ $7742 label=HitObject_TestFinishFlag
  $7742,$02 Jump to #R$77A2 if this is the finish flag (the colour isn't #N$46).
N $7744 The player has crashed. Remove all the objects in this part of the
. level, and then bring back just the one which was hit.
@ $7744 label=HitObject_Crash
  $7744,$06 No operation.
  $774A,$02 Restore the return address and the object pointer from the stack.
. The return address isn't needed.
  $774C,$03 Point #REGhl at the objects using *#R$783E.
  $774F,$03 Set the size of each object in #REGbc (#N($0008,$04,$04) bytes).
  $7752,$01 Set a counter in #REGa of #N$08 objects.
@ $7753 label=HitObject_RemoveLoop
  $7753,$02 Mark the object as removed.
  $7755,$01 Move to the next object.
  $7756,$01 Decrease the object counter by one.
  $7757,$02 Jump back to #R$7753 until all the objects have been removed.
  $7759,$04 Point #REGhl at the start of the object which was hit.
  $775D,$02 Bring this object back.
N $775F Flash between the player and what they hit. #R$EC2A also jumps here, but
. with #REGhl pointing to the race flag.
N $775F #HTML(#AUDIO0(crash.wav)(#INCLUDE(Crash)))
@ $775F label=Crash
  $775F,$01 Stash the object pointer on the stack.
  $7760,$02 Set a counter in #REGb of #N$06 flashes.
N $7762 Show just the player, with a red border and a low noise.
@ $7762 label=Crash_Loop
  $7762,$01 Stash the flash counter on the stack.
  $7763,$03 Call #R$68AD.
  $7766,$03 Call #R$6B2D.
  $7769,$02 Set the delay between speaker flips to #N$28.
  $776B,$03 Set a counter in #REGhl of #N$0800 speaker flips.
  $776E,$02 Set the border to #INK$02.
@ $7770 label=Crash_LowNoiseLoop
  $7770,$02 Send #REGa to the speaker (port #N$FE).
  $7772,$02,b$01 Flip the speaker (bit 4) on/ off.
  $7774,$01 Keep the speaker and border value in #REGd.
  $7775,$01 Copy the delay into #REGb.
@ $7776 label=Crash_LowNoiseDelayLoop
  $7776,$02 Keep looping back to #R$7776 until the delay is over.
  $7778,$01 Decrease the counter by one.
  $7779,$02 Check if the counter has reached zero.
  $777B,$01 Fetch the speaker and border value again.
  $777C,$02 Jump back to #R$7770 until the noise is over.
N $777E Show just the object which was hit, with a yellow border and a higher
. noise.
  $777E,$03 Call #R$68AD.
  $7781,$03 Call #R$7314.
  $7784,$02 Set the delay between speaker flips to #N$14.
  $7786,$03 Set a counter in #REGhl of #N$1000 speaker flips.
  $7789,$02 Set the border to #INK$06.
@ $778B label=Crash_HighNoiseLoop
  $778B,$02 Send #REGa to the speaker (port #N$FE).
  $778D,$02,b$01 Flip the speaker (bit 4) on/ off.
  $778F,$01 Keep the speaker and border value in #REGd.
  $7790,$01 Copy the delay into #REGb.
@ $7791 label=Crash_HighNoiseDelayLoop
  $7791,$02 Keep looping back to #R$7791 until the delay is over.
  $7793,$01 Decrease the counter by one.
  $7794,$02 Check if the counter has reached zero.
  $7796,$01 Fetch the speaker and border value again.
  $7797,$02 Jump back to #R$778B until the noise is over.
  $7799,$01 Restore the flash counter from the stack.
  $779A,$02 Decrease the flash counter by one and loop back to #R$7762 until all
. the flashes are done.
N $779C Remove the object which was hit too, then put the player back on the
. bike.
  $779C,$01 Restore the object pointer from the stack.
  $779D,$02 Mark the object as removed.
  $779F,$03 Jump to #R$6ED4.
N $77A2 The player reached the finish flag before the ghostrider, which
. completes the level.
@ $77A2 label=LevelComplete
  $77A2,$06 No operation.
  $77A8,$0A Add #N$03E8 to *#R$7844.
  $77B2,$03 Call #R$7420.
  $77B5,$03 Call #R$68AD.
  $77B8,$04 No operation.
  $77BC,$05 Write #N$05 to *#R$7839.
  $77C1,$03 Call #R$ED39.
N $77C4 Print the "#STR($BAC6,$03,$20)" messaging in the footer.
N $77C4 #HTML(#FONT$3D00,attr=$9F,chars=0(NEW CODE ABCDE-PRESS KEY TO
. PLAY)(new-code))
  $77C4,$02 Set #REGa to #COLOUR$9F.
  $77C6,$03 Point #REGhl at #R$BAC6.
  $77C9,$03 Call #R$74C3.
N $77CC Play the "level complete" audio.
N $77CC #HTML(#AUDIO0(level-complete.wav)(#INCLUDE(LevelComplete)))
  $77CC,$03 Call #R$EC5E.
N $77CF Wait for the player to be ready for the next level.
@ $77CF label=LevelComplete_Input
  $77CF,$03 Call #R$6828.
  $77D2,$03 Jump to #R$77CF until any key is pressed.
  $77D5,$03 Call #R$7535.
  $77D8,$03 Jump to #R$6CAD.

u $77DB

c $77E0 Ghostrider Finished
@ $77E0 label=GhostriderFinished
D $77E0 The ghostrider won the race, so the game is over.
  $77E0,$06 No operation.
N $77E6 Print the "#STR($78AC,$03,$20)" messaging in the footer.
N $77E6 #HTML(#FONT$3D00,attr=$87,chars=0(THE GHOSTRIDER HAS
. FINISHED)(ghostrider-finished))
  $77E6,$02 Set #REGa to #COLOUR$87.
  $77E8,$03 Point #REGhl at #R$78AC.
  $77EB,$03 Call #R$74C3.
N $77EE Play the "ghostrider has finished" audio.
N $77EE #HTML(#AUDIO0(ghostrider-finished.wav)(#INCLUDE(GhostriderFinished)))
  $77EE,$03 Call #R$EC68.
N $77F1 Set the player lives to #N$01 this is decreased to #N$00 by #R$7552 so
. is how the player receives a "Game Over".
  $77F1,$05 Write #N$01 to *#R$7839.
  $77F6,$03 Jump to #R$7552.

u $77F9
  $77F9,$07

g $7800 Scroll Data
@ $7800 label=ScrollData
D $7800 The column of terrain patterns which is about to scroll on to the
. screen, as fetched by #R$6564. It covers #N$14 rows, but the playarea only
. shows the #N$10 which start from #R$7802.
B $7800,$14,$02
@ $7802 label=ScrollData_VisibleRows

g $7814 Scroll Count
@ $7814 label=ScrollCount
D $7814 The number of times the playarea has scrolled since #R$67E9 last checked
. it. The attributes only move after every #N$02 scrolls.
B $7814,$01

g $7815 Scroll Direction Total
@ $7815 label=ScrollDirectionTotal
D $7815 Each scroll adds its direction to this. #R$67E9 moves the attributes
. left if it's #N($02), does nothing if it's #N($00), and moves them right for
. anything else.
B $7815,$01
B $7816,$01

g $7817 Current Screen Position
@ $7817 label=Current_ScreenPosition
D $7817 The position in the level which the playarea has scrolled to.
W $7817,$02

g $7819 Scroll Phase Counter
@ $7819 label=ScrollPhase_Counter
D $7819 Counts the #N$08 steps it takes to scroll one whole terrain block. Each
. step is #N$04 pixels.
B $7819,$01

g $781A Movement Delay
@ $781A label=MovementDelay
D $781A The number of frames to wait before the playarea moves again. The faster
. the player is moving, the lower this is.
B $781A,$01

g $781B Active Sprite Blocks
@ $781B label=ActiveSpriteBlocks
D $781B The number of sprite character blocks (8x8 pixels) currently active.
.
. A single sprite may span multiple character blocks, this is where it's
. tracked.
B $781B,$01

g $781C Pointer: Sprite Background Buffer
@ $781C label=SpriteBackgroundBuffer_Pointer
D $781C Pointer to buffer containing saved background data for sprite removal.
W $781C,$02

g $781E Random Number Seed
@ $781E label=RandomNumberSeed
D $781E See #R$6414 for how this is generated.
W $781E,$02

g $7820 Current Level
@ $7820 label=CurrentLevel
D $7820 Starts from #N($00), and stays at #N$07 once the player reaches the last
. level.
B $7820,$01

g $7821 Last Speed
@ $7821 label=LastSpeed
D $7821 Follows #R$7822 one step at a time, so that the two can be compared.
B $7821,$01

g $7822 Speed
@ $7822 label=Speed
D $7822 #N$80 or higher is moving right, and lower than #N$80 is moving left.
. The further away from #N($80), the faster the player is moving.
B $7822,$01

g $7823 Target Speed
@ $7823 label=TargetSpeed
D $7823 The speed set by the player's controls, in the same format as #R$7822,
. which moves towards this one step at a time. It is also shown on the rev
. counter.
B $7823,$01

g $7824 Draw Sprites Flag
@ $7824 label=DrawSpritesFlag
D $7824 The sprites are drawn on the next frame if this is #N$00.
B $7824,$01

g $7825 Sprite State
@ $7825 label=SpriteState
D $7825 The number of overlapping pixel lines found by #R$73F2.
B $7825,$01

g $7826 Fixed Speed Flag
@ $7826 label=FixedSpeedFlag
D $7826 Set by the terrain the player is on. The speed doesn't follow the
. player's controls while this isn't #N$00.
B $7826,$01

g $7827 Speed Change Delay
@ $7827 label=SpeedChangeDelay
D $7827 Counts down from #N$03. While the player is speeding up, #R$7821 only
. changes when this has reached #N$00.
B $7827,$01

g $7828 Player Input
@ $7828 label=PlayerInput
D $7828 Relates to the direction for the current player input.
. #TABLE(default,centre,centre)
. { =h Byte | =h Meaning }
. { #N$00 | No input }
. { #N$01 | Right }
. { #N$02 | Left }
. { #N$04 | Down }
. { #N$08 | Up }
. TABLE#
B $7828,$01

g $7829 Braking Flag
@ $7829 label=BrakingFlag
D $7829 Set to #N$02 while the player is braking, or #N$00 if not.
B $7829,$01

g $782A Action
@ $782A label=Action
D $782A #N$00 while the player is riding normally. Any other value means that
. the player has crashed.
B $782A,$01

g $782B Alternate Frame Flag
@ $782B label=AlternateFrameFlag
D $782B Flips between #N$00 and #N$01 on every frame.
B $782B,$01

g $782C Control Method Pointer
@ $782C label=ControlMethod_Pointer
D $782C Points to the routine which reads the player's input. In demo mode, this
. is #R$73B7.
W $782C,$02

g $782E Level Progress Pointer
@ $782E label=LevelProgressPointer
D $782E Points to where the player is in #R$9E00.
W $782E,$02

g $7830 Terrain Section Position
@ $7830 label=TerrainSectionPosition
D $7830 How far the player is through the current terrain section (#N$00-#N$07).
B $7830,$01

g $7831 Terrain Section Pointer
@ $7831 label=TerrainSectionPointer
D $7831 Points to the current terrain section in #R$BB00.
W $7831,$02

g $7833 Player Y Position
@ $7833 label=PlayerPosition_Y
D $7833 The character row which the player is drawn on.
B $7833,$01

g $7834 Player Sprite ID
@ $7834 label=PlayerSpriteID
D $7834 The entry in #R$BE00 for the player's sprite.
B $7834,$01

g $7835 Engine Revs
@ $7835 label=EngineRevs
D $7835 Sets the rev counter and the pitch of the engine.
B $7835,$01

g $7836 Restart Position
@ $7836 label=RestartPosition
D $7836 The level position which the player goes back to after a crash.
W $7836,$02

g $7838 Restart Speed
@ $7838 label=RestartSpeed
D $7838 The speed when #R$7836 was stored. After a crash, the player faces the
. opposite direction to this.
B $7838,$01

g $7839 Lives
@ $7839 label=Lives
D $7839 Set to #N$05 at the start of a game, and after completing a level.
B $7839,$01

g $783A Crash Sequence Pointer
@ $783A label=CrashSequence_Pointer
D $783A Points to the next step of the crash animation, which is played by
. #R$6E18.
W $783A,$02

g $783C Fuel
@ $783C label=Fuel
D $783C A full tank is #N$3400.
W $783C,$02

g $783E Objects Pointer
@ $783E label=ObjectsPointer
D $783E Points to the objects in this part of the level.
W $783E,$02

g $7840 Race Flag
@ $7840 label=RaceFlag
D $7840 Set to #N$01 while the player is racing the ghostrider.
B $7840,$01

g $7841 Ghostrider Position
@ $7841 label=GhostriderPosition
D $7841 Decreases as the ghostrider heads for the finish.
W $7841,$02

g $7843 Ghostrider Delay
@ $7843 label=GhostriderDelay
D $7843 Counts down to the next time the ghostrider moves.
B $7843,$01

g $7844 Score
@ $7844 label=Score
D $7844 The player's score for the current game.
W $7844,$02

g $7846 Last Printed Score
@ $7846 label=LastPrintedScore
D $7846 The score is only printed again when it's different to this.
W $7846,$02

g $7848 High Score
@ $7848 label=HighScore
D $7848 Updated by #R$757E when the player beats it.
W $7848,$02
B $784A,$01

g $784B Displayed Score
@ $784B label=DisplayedScore
D $784B The five digits of the score, ready to be printed.
B $784B,$05

g $7850 Control Method
@ $7850 label=ControlMethod
D $7850 Pointer to the routine which will handle retrieving the player controls.
W $7850,$02

g $7852 Freeze Timer
@ $7852 label=FreezeTimer
D $7852 Counts down while the objects are frozen.
B $7852,$01

g $7853 User-Defined KeyMap
@ $7853 label=UserDefinedKeyMap
D $7853 The keys for left, right, up, down and freeze (in this order).
B $7853,$01
B $7854,$01
B $7855,$01
B $7856,$01
B $7857,$01

g $7858 Previous Keys Input
@ $7858 label=PreviousKeysInput
D $7858 The input which #R$EB00 found the last time it was called.
B $7858,$01
B $7859,$01

g $785A Frame Count
@ $785A label=FrameCount
D $785A The value that the low byte of #SKOOLKID$5C78(FRAMES) will have when the
. next frame starts.
B $785A,$01

g $785B AGF Interface KeyMap
@ $785B label=AGFInterfaceKeyMap
D $785B The keys which the AGF interface sends. They're copied to #R$7853.
B $785B,$01
B $785C,$01
B $785D,$01
B $785E,$01
B $785F,$01

u $7860
  $7860,$04

b $7864 Graphics: Blank
@ $7864 label=Graphics_Blank
  $7864,$08 #UDGTABLE(default,centre) { #UDG$7864 } UDGTABLE#

b $786C Graphics: Up Arrow Head
@ $786C label=Graphics_UpArrowHead_Left
D $786C Only one arrow is ever lit on the panel. The up arrow is this head with
. #R$787C below it.
N $786C The complete up arrow:
. #UDGTABLE(default,centre)
. { #UDGARRAY$02,attr=$06,scale=$04,step=$01($786C-$7884-$08)(up-arrow) }
. UDGTABLE#
  $786C,$08 #UDGTABLE(default,centre)
. { #UDG$786C,attr=$06(up-arrow-head-left) }
. UDGTABLE#
@ $7874 label=Graphics_UpArrowHead_Right
  $7874,$08 #UDGTABLE(default,centre)
. { #UDG$7874,attr=$06(up-arrow-head-right) }
. UDGTABLE#

b $787C Graphics: Arrow Middle
@ $787C label=Graphics_ArrowMiddle_Left
D $787C Shared by both arrows. It goes below #R$786C to make the up arrow, or
. above #R$788C to make the down arrow.
  $787C,$08 #UDGTABLE(default,centre)
. { #UDG$787C,attr=$06(arrow-middle-left) }
. UDGTABLE#
@ $7884 label=Graphics_ArrowMiddle_Right
  $7884,$08 #UDGTABLE(default,centre)
. { #UDG$7884,attr=$06(arrow-middle-right) }
. UDGTABLE#

b $788C Graphics: Down Arrow Head
@ $788C label=Graphics_DownArrowHead_Left
D $788C The down arrow is this head with #R$787C above it.
N $788C The complete down arrow:
. #UDGTABLE(default,centre)
. { #UDGARRAY$02,attr=$06,scale=$04,step=$01($787C-$7894-$08)(down-arrow) }
. UDGTABLE#
  $788C,$08 #UDGTABLE(default,centre)
. { #UDG$788C,attr=$06(down-arrow-head-left) }
. UDGTABLE#
@ $7894 label=Graphics_DownArrowHead_Right
  $7894,$08 #UDGTABLE(default,centre)
. { #UDG$7894,attr=$06(down-arrow-head-right) }
. UDGTABLE#

b $789C Graphics: Bike (Start Screen)
@ $789C label=Graphics_StartScreenBike
N $789C #UDGARRAY$02,attr=$1F,scale=$04,step=$01((#PC)-(#PC+$08)-$08)(bike)
  $789C,$10,$08

t $78AC Messaging: Ghostrider Is Finished
@ $78AC label=Messaging_GhostriderFinished
  $78AC,$20 "#STR(#PC,$04,$20)".

b $78CC Data: Engine Sound
@ $78CC label=Data_EngineSound
D $78CC The delays which #R$6D49 uses for the engine. The first #N$04 bytes are
. also used for the sound of crashing and braking, as two pairs of a length and
. a delay.
  $78CC,$14,$08

b $78E0 Graphics: Carousel
@ $78E0 label=Graphics_Carousel
D $78E0 This is bit rotated by the routine at: #R$6E18.
  $78E0,$20,$04 #UDGTABLE
. { #UDGARRAY$04,attr=$06,scale=$04,step=$04((#PC)-(#PC+$1C)-$01-$20)(carousel) }
. UDGTABLE#

b $7900 Table: Random Numbers
@ $7900 label=Table_RandomNumbers
D $7900 #R$6400 works through these in order, and then starts again.
  $7900,$0300,$08

b $7C00 Data: Terrain Patterns
@ $7C00 label=Data_TerrainPatterns
D $7C00 Each pattern is half a character block (#N$04 pixels) wide, and has
. #N$04 bytes: one for every other pixel line. Only bits 0-3 are used. The
. blocks in #R$8000 are made from these. #R$6700 picks the colour from the
. pattern number.
N $7C00 The ground, along with the patterns from #R$7E40 onwards.
. #INK$04.
N $7C00 The pattern number is also the picture. Each pair of bits is one line,
. from bits 6-7 for the top line down to bits 0-1 for the bottom one. The higher
. bit of the pair is the second pixel, and the lower bit is the fourth. The only
. ground patterns which don't follow this are #N$0E and
. #N$AB-#N$B1.
  $7C00,$04 #N((#PC-$7C00)/$04):
. #UDGTABLE(default,centre)
. { #TERRAINPATTERN((#PC-$7C00)/$04,$04) }
. UDGTABLE#
L $7C00,$04,$0F,$02
N $7C3C The "ICE" signs, and one of the buses. #INK$05.
  $7C3C,$04 #N((#PC-$7C00)/$04):
. #UDGTABLE(default,centre)
. { #TERRAINPATTERN((#PC-$7C00)/$04,$05) }
. UDGTABLE#
L $7C3C,$04,$2E,$02
N $7CF4 One of the cars. #INK$06.
  $7CF4,$04 #N((#PC-$7C00)/$04):
. #UDGTABLE(default,centre)
. { #TERRAINPATTERN((#PC-$7C00)/$04,$06) }
. UDGTABLE#
L $7CF4,$04,$14,$02
N $7D44 The other bus. #INK$02.
  $7D44,$04 #N((#PC-$7C00)/$04):
. #UDGTABLE(default,centre)
. { #TERRAINPATTERN((#PC-$7C00)/$04,$02) }
. UDGTABLE#
L $7D44,$04,$1E,$02
N $7DBC The "GAS" sign, and the other car. #INK$03.
  $7DBC,$04 #N((#PC-$7C00)/$04):
. #UDGTABLE(default,centre)
. { #TERRAINPATTERN((#PC-$7C00)/$04,$03) }
. UDGTABLE#
L $7DBC,$04,$21,$02
N $7E40 The rest of the ground, which follows the same rule as #R$7C00.
. #INK$04. Not every combination is needed, so #N$5A of the ground patterns
. aren't used by any block.
@ $7E40 label=Data_TerrainPatterns_RestOfGround
  $7E40,$04 #N((#PC-$7C00)/$04):
. #UDGTABLE(default,centre)
. { #TERRAINPATTERN((#PC-$7C00)/$04,$04) }
. UDGTABLE#
L $7E40,$04,$70,$02

b $8000 Graphics: Terrain
@ $8000 label=Graphics_Terrain
D $8000 Each type of terrain block uses #N$20 bytes: #N$08 columns of #N$04
. patterns, which are numbers from #R$7C00. #R$6564 fetches a column of these to
. scroll on to the playarea.
  $8000,$20 #N((#PC-$8000)/$20):
. #UDGTABLE(default,centre)
. { #TERRAIN((#PC-$8000)/$20) }
. UDGTABLE#
L $8000,$20,$4B

g $8960 Data: Level Sections
@ $8960 label=Data_LevelSection_One
D $8960 Every level starts and finishes with the first section. #R$6500 picks
. the sections in between at random from the rest.
N $8960 Section #N$01.
B $8960,$A0,$20
N $8A00 Section #N$02.
@ $8A00 label=Data_LevelSection_Two
B $8A00,$A0,$20
N $8AA0 Section #N$03.
@ $8AA0 label=Data_LevelSection_Three
B $8AA0,$A0,$20
N $8B40 Section #N$04.
@ $8B40 label=Data_LevelSection_Four
B $8B40,$A0,$20
N $8BE0 Section #N$05.
@ $8BE0 label=Data_LevelSection_Five
B $8BE0,$A0,$20
N $8C80 Section #N$06.
@ $8C80 label=Data_LevelSection_Six
B $8C80,$A0,$20
N $8D20 Section #N$07.
@ $8D20 label=Data_LevelSection_Seven
B $8D20,$A0,$20
N $8DC0 Section #N$08.
@ $8DC0 label=Data_LevelSection_Eight
B $8DC0,$A0,$20
N $8E60 Section #N$09.
@ $8E60 label=Data_LevelSection_Nine
B $8E60,$A0,$20
N $8F00 Section #N$0A.
@ $8F00 label=Data_LevelSection_Ten
B $8F00,$A0,$20
N $8FA0 Section #N$0B.
@ $8FA0 label=Data_LevelSection_Eleven
B $8FA0,$A0,$20
N $9040 Section #N$0C.
@ $9040 label=Data_LevelSection_Twelve
B $9040,$A0,$20
N $90E0 Section #N$0D.
@ $90E0 label=Data_LevelSection_Thirteen
B $90E0,$A0,$20
N $9180 Section #N$0E.
@ $9180 label=Data_LevelSection_Fourteen
B $9180,$A0,$20
N $9220 Section #N$0F.
@ $9220 label=Data_LevelSection_Fifteen
B $9220,$A0,$20
N $92C0 Section #N$10.
@ $92C0 label=Data_LevelSection_Sixteen
B $92C0,$A0,$20
N $9360 Section #N$11.
@ $9360 label=Data_LevelSection_Seventeen
B $9360,$A0,$20
N $9400 Section #N$12.
@ $9400 label=Data_LevelSection_Eighteen
B $9400,$A0,$20
N $94A0 Section #N$13.
@ $94A0 label=Data_LevelSection_Nineteen
B $94A0,$A0,$20
N $9540 Section #N$14.
@ $9540 label=Data_LevelSection_Twenty
B $9540,$A0,$20
N $95E0 Section #N$15.
@ $95E0 label=Data_LevelSection_TwentyOne
B $95E0,$A0,$20
N $9680 Section #N$16.
@ $9680 label=Data_LevelSection_TwentyTwo
B $9680,$A0,$20
N $9720 Section #N$17.
@ $9720 label=Data_LevelSection_TwentyThree
B $9720,$A0,$20
N $97C0 Section #N$18.
@ $97C0 label=Data_LevelSection_TwentyFour
B $97C0,$A0,$20
N $9860 Section #N$19.
@ $9860 label=Data_LevelSection_TwentyFive
B $9860,$A0,$20
N $9900 Section #N$1A.
@ $9900 label=Data_LevelSection_TwentySix
B $9900,$A0,$20
N $99A0 Section #N$1B.
@ $99A0 label=Data_LevelSection_TwentySeven
B $99A0,$A0,$20
N $9A40 Section #N$1C.
@ $9A40 label=Data_LevelSection_TwentyEight
B $9A40,$A0,$20
N $9AE0 Section #N$1D.
@ $9AE0 label=Data_LevelSection_TwentyNine
B $9AE0,$A0,$20
N $9B80 Section #N$1E.
@ $9B80 label=Data_LevelSection_Thirty
B $9B80,$A0,$20
N $9C20 Section #N$1F.
@ $9C20 label=Data_LevelSection_ThirtyOne
B $9C20,$A0,$20
N $9CC0 Section #N$20.
@ $9CC0 label=Data_LevelSection_ThirtyTwo
B $9CC0,$A0,$20
N $9D60 Section #N$21.
@ $9D60 label=Data_LevelSection_ThirtyThree
B $9D60,$A0,$20

g $9E00 Level Buffer
@ $9E00 label=LevelBuffer
D $9E00 #N$0A rows of #N($0100,$04,$04) columns, which hold the current level as
. sections of #N$05 rows x #N$20 columns. The first #N$08 sections are side by
. side in the top #N$05 rows, and the level then carries on in the bottom #N$05
. rows.
N $9E00 Row #N($01+(#PC-$9E00)/$0100).
B $9E00,$0100,$20
L $9E00,$0100,$0A
@ $9F20 label=LevelBuffer_SecondSection_SecondRow
@ $A100 label=LevelBuffer_FourthRow
@ $A1E0 label=LevelBuffer_DemoStart

t $A800 Messaging: Start Screen
@ $A800 label=Messaging_StartScreen
  $A800,$20 "#STR(#PC,$04,$20)".
  $A820,$20 "#STR(#PC,$04,$20)".
  $A840,$20 "#STR(#PC,$04,$20)".
  $A860,$20 "#STR(#PC,$04,$20)".
  $A880,$20 "#STR(#PC,$04,$20)".
  $A8A0,$20 "#STR(#PC,$04,$20)".
  $A8C0,$20 "#STR(#PC,$04,$20)".
  $A8E0,$20 "#STR(#PC,$04,$20)".

b $A900 Start Page Footer
@ $A900 label=Footer_StartScreen
N $A900 #SCR$02,$00,$00,$20,$08,$A900,$B100(footer)
  $A900,$0800,$20 Pixels.
  $B100,$0100,$20 Attributes.

b $B200 Sprite Background Buffer
@ $B200 label=SpriteBackgroundBuffer
  $B200,$0200,$08

b $B400 Data: Level Section Joins
@ $B400 label=Data_LevelSectionJoins
D $B400 The terrain blocks which #R$6440 uses to join two sections of the level
. together. Each join is three columns of four blocks, and each line below is
. one column, from top to bottom.
N $B400 Leaves on the #MAP((#PC-$B400)/$24)(fifth,0:third,1:fourth) row, and
. enters on the
. #MAP((#PC-$B400)/$0C-(#PC-$B400)/$24*$03)(fifth,0:third,1:fourth) row.
N $B400 #UDGTABLE(default,centre)
. { #TERRAINJOIN((#PC-$B400)/$0C) }
. UDGTABLE#
  $B400,$0C,$04
L $B400,$0C,$09
@ $B424 label=Data_LevelSectionJoins_FourthRow
@ $B448 label=Data_LevelSectionJoins_FifthRow

g $B46C Terrain Data
@ $B46C label=Data_TerrainObject_Hump
D $B46C Copied into #R$9E00 by #R$64AA, which picks each one at random.
N $B46C Terrain object #N($01): a hump.
B $B46C,$04 The blocks to place, from left to right.
B $B470,$02 Nothing goes on the row below.
N $B472 Terrain object #N($02): ice, with a sign at either end.
@ $B472 label=Data_TerrainObject_Ice
B $B472,$04 The blocks to place, from left to right.
B $B476,$02 Nothing goes on the row below.
N $B478 Terrain object #N($03): the cyan bus, with a ramp at either end.
@ $B478 label=Data_TerrainObject_CyanBus
B $B478,$04 The blocks to place, from left to right.
B $B47C,$02 The bottom of the bus, for the row below.
N $B47E Terrain object #N($04): the red bus, with a ramp at either end.
@ $B47E label=Data_TerrainObject_RedBus
B $B47E,$04 The blocks to place, from left to right.
B $B482,$02 The bottom of the bus, for the row below.
N $B484 Terrain object #N($05): the same as #R$B478.
@ $B484 label=Data_TerrainObject_CyanBus_Copy
B $B484,$04 The blocks to place, from left to right.
B $B488,$02 The bottom of the bus, for the row below.
N $B48A Terrain object #N($06): the same as #R$B47E.
@ $B48A label=Data_TerrainObject_RedBus_Copy
B $B48A,$04 The blocks to place, from left to right.
B $B48E,$02 The bottom of the bus, for the row below.
N $B490 Terrain object #N($07): the yellow car, with a ramp at either end.
@ $B490 label=Data_TerrainObject_YellowCar
B $B490,$04 The blocks to place, from left to right.
B $B494,$02 Nothing goes on the row below.
N $B496 Terrain object #N($08): the magenta car, with a ramp at either end.
@ $B496 label=Data_TerrainObject_MagentaCar
B $B496,$04 The blocks to place, from left to right.
B $B49A,$02 Nothing goes on the row below.

g $B49C Table: Speedometer Attributes
@ $B49C label=Table_SpeedometerAttributes
D $B49C Used by the routine at #R$6880.
N $B49C These attribute bytes are copied to the attribute buffer using #R$6893.
. The idea is that, #N$0C bytes are copied to represent the speed gauge, but
. where they start from is determined by a calculation on the speed.
.
. The absolute minimum speed is #N$80 for right movement and #N$7F for left
. movement, so after the calculation will use a starting address of #N$B4A7 to
. copy the #N$0C bytes.
.
. The maximum speeds are #N$96 for right movement and #N$69 for left movement,
. these both use a starting address of #N$B49C to copy the #N$0C bytes.
B $B49C,$01 Attribute: #COLOUR(#PEEK(#PC)).
L $B49C,$01,$17,$02

u $B4B3
B $B4B3,$09,$08

g $B4BC Table: Rev Counter Positions
@ $B4BC label=Table_RevCounterPositions
D $B4BC Used by the routine at #R$6D28.
N $B4BC The low byte of the address within #R$B49C to copy the attributes from,
. for each speed.
B $B4BC,$20,$08

g $B4DC Actions Jump Table
@ $B4DC label=JumpTable_Actions
D $B4DC Used by the routine at #R$6A27.
W $B4DC,$02 #D(#PEEK(#PC)+#PEEK(#PC+$01)*$0100).
L $B4DC,$02,$07

u $B4EA

b $B500 Table: Terrain Routes
@ $B500 label=Table_TerrainRoutes
D $B500 Used by #R$6996 to find which section of #R$BB00 comes next, for each
. block in #R$9E00. The first three rows are for moving right, and the next
. three are for moving left. Of these, the first is for arriving from the row
. below, the second is from the same row, and the third is from the row above.
. Each row holds the routes for pressing down, neither, and up, which are often
. all the same.
N $B500 Terrain block #N((#PC-$B500)/$12).
. #UDGTABLE(default,centre)
. { #TERRAIN((#PC-$B500)/$12) }
. UDGTABLE#
  $B500,$03 Moving right, from the row below:
. #ROUTES(#PC).
  $B503,$03 Moving right, from the same row:
. #ROUTES(#PC).
  $B506,$03 Moving right, from the row above:
. #ROUTES(#PC).
  $B509,$03 Moving left, from the row below:
. #ROUTES(#PC).
  $B50C,$03 Moving left, from the same row:
. #ROUTES(#PC).
  $B50F,$03 Moving left, from the row above:
. #ROUTES(#PC).
L $B500,$12,$4B

t $BA46 Messaging: Game Over
@ $BA46 label=Messaging_GameOver
  $BA46,$20 "#STR(#PC,$04,$20)".

t $BA66 Messaging: Demo Mode
@ $BA66 label=Messaging_DemoMode
  $BA66,$20 "#STR(#PC,$04,$20)".

t $BA86 Messaging: Out Of Fuel
@ $BA86 label=Messaging_OutOfFuel
  $BA86,$20 "#STR(#PC,$04,$20)".

t $BAA6 Messaging: The Race Is On
@ $BAA6 label=Messaging_RaceIsOn
  $BAA6,$20 "#STR(#PC,$04,$20)".

t $BAC6 Messaging: New Code
@ $BAC6 label=Messaging_NewCode
  $BAC6,$20 "#STR(#PC,$04,$20)".

b $BAE6 Table: Fuel Gauge Attributes
@ $BAE6 label=Table_FuelGaugeAttributes
D $BAE6 #R$763C copies #N$0C of these attributes to the fuel gauge. It starts
. from #N$BAE6 for a full tank, and moves along by one as each part of the tank
. empties.
  $BAE6,$01 Attribute: #COLOUR(#PEEK(#PC)).
L $BAE6,$01,$1A

b $BB00 Table: Terrain Sections
@ $BB00 label=Table_TerrainSections
D $BB00 Each terrain section is #N$04 bytes. Nothing in #R$B500 leads to
. sections #N$24 to #N$27.
. #TABLE(default,centre,centre)
. { =h Byte | =h Meaning }
. { #N$01 | The record in #R$C000 for the player }
. { #N$02 | The offset into #R$C300 for objects }
. { #N$03 | Bit 7: moves up a row, bit 6: moves down a row,
. bits 0-5: the section for the opposite direction }
. { #N$04 | The speed which demo mode aims for }
. TABLE#
N $BB00 Terrain section #N((#PC-$BB00)/$04).
  $BB00,$04
L $BB00,$04,$28

t $BBA0 Messaging: Level Names
D $BBA0 Printed by #R$74DC.
N $BBA0 Level 1.
@ $BBA0 label=Messaging_TheBouncingHedgehogs
B $BBA0,$01 Attribute #COLOUR(#PEEK(#PC)).
  $BBA1,$1B,$09 #UDGTABLE(default,centre)
. { #FONT$3D00,attr=$42,chars=0(   THE   )(level-01-01) }
. { #FONT$3D00,attr=$42,chars=0(BOUNCING )(level-01-02) }
. { #FONT$3D00,attr=$42,chars=0(HEDGEHOGS)(level-01-03) }
. UDGTABLE#
N $BBBC Level 2.
@ $BBBC label=Messaging_TheWilyWallabies
B $BBBC,$01 Attribute #COLOUR(#PEEK(#PC)).
  $BBBD,$1B,$09 #UDGTABLE(default,centre)
. { #FONT$3D00,attr=$45,chars=0(   THE   )(level-02-01) }
. { #FONT$3D00,attr=$45,chars=0(  WILY   )(level-02-02) }
. { #FONT$3D00,attr=$45,chars=0(WALLABIES)(level-02-03) }
. UDGTABLE#
N $BBD8 Level 3.
@ $BBD8 label=Messaging_TheKillerBees
B $BBD8,$01 Attribute #COLOUR(#PEEK(#PC)).
  $BBD9,$1B,$09 #UDGTABLE(default,centre)
. { #FONT$3D00,attr=$46,chars=0(   THE   )(level-03-01) }
. { #FONT$3D00,attr=$46,chars=0( KILLER  )(level-03-02) }
. { #FONT$3D00,attr=$46,chars=0(  BEES   )(level-03-03) }
. UDGTABLE#
N $BBF4 Level 4.
@ $BBF4 label=Messaging_AllThatBounces
B $BBF4,$01 Attribute #COLOUR(#PEEK(#PC)).
  $BBF5,$1B,$09 #UDGTABLE(default,centre)
. { #FONT$3D00,attr=$50,chars=0(   ALL   )(level-04-01) }
. { #FONT$3D00,attr=$50,chars=0(  THAT   )(level-04-02) }
. { #FONT$3D00,attr=$50,chars=0( BOUNCES )(level-04-03) }
. UDGTABLE#
N $BC10 Level 5.
@ $BC10 label=Messaging_TheSwarm
B $BC10,$01 Attribute #COLOUR(#PEEK(#PC)).
  $BC11,$1B,$09 #UDGTABLE(default,centre)
. { #FONT$3D00,attr=$70,chars=0(   THE   )(level-05-01) }
. { #FONT$3D00,attr=$70,chars=0(  SWARM  )(level-05-02) }
. { #FONT$3D00,attr=$70,chars=0(         )(level-05-03) }
. UDGTABLE#
N $BC2C Level 6.
@ $BC2C label=Messaging_SpringAndSting
B $BC2C,$01 Attribute #COLOUR(#PEEK(#PC)).
  $BC2D,$1B,$09 #UDGTABLE(default,centre)
. { #FONT$3D00,attr=$56,chars=0( SPRING  )(level-06-01) }
. { #FONT$3D00,attr=$56,chars=0(   AND   )(level-06-02) }
. { #FONT$3D00,attr=$56,chars=0(  STING  )(level-06-03) }
. UDGTABLE#
N $BC48 Level 7.
@ $BC48 label=Messaging_NightmarePark
B $BC48,$01 Attribute #COLOUR(#PEEK(#PC)).
  $BC49,$1B,$09 #UDGTABLE(default,centre)
. { #FONT$3D00,attr=$44,chars=0(NIGHTMARE)(level-07-01) }
. { #FONT$3D00,attr=$44,chars=0(  PARK   )(level-07-02) }
. { #FONT$3D00,attr=$44,chars=0(         )(level-07-03) }
. UDGTABLE#
N $BC64 Level 8.
@ $BC64 label=Messaging_AbandonAllHope
B $BC64,$01 Attribute #COLOUR(#PEEK(#PC)).
  $BC65,$1B,$09 #UDGTABLE(default,centre)
. { #FONT$3D00,attr=$D6,chars=0( ABANDON )(level-08-01) }
. { #FONT$3D00,attr=$D6,chars=0(   ALL   )(level-08-02) }
. { #FONT$3D00,attr=$D6,chars=0(  HOPE!  )(level-08-03) }
. UDGTABLE#

b $BC80 Crash Sequence: Hit Wall
@ $BC80 label=CrashSequence_HitWall_Right
D $BC80 Chosen by #R$6F4A, and played by #R$6E18. Each step is a sprite ID,
. followed by the movement and delay. The pictures leave out the playarea, which
. scrolls behind the player.
N $BC80 The player is moving right.
  $BC80,$02 #CRASHSTEP(#PC,$BC80,$0D,$0D,$03,$04,$05)
L $BC80,$02,$07,$02
  $BC8E,$01 Terminator, with the carousel #N$03 columns to the right.
N $BC8F The player is moving left.
@ $BC8F label=CrashSequence_HitWall_Left
  $BC8F,$02 #CRASHSTEP(#PC,$BC8F,$12,$0F,$03,$04,$05)
L $BC8F,$02,$07,$02
  $BC9D,$01 Terminator, with the carousel #N$02 columns to the left.
E $BC80 #UDGTABLE(default,centre,centre)
. { =h Moving Right
. | =h Moving Left }
. { #CRASHANIMATION($BC80,$07)
. | #CRASHANIMATION($BC8F,$07) }
. UDGTABLE#

b $BC9E Crash Sequence: Downhill
@ $BC9E label=CrashSequence_Downhill_Right
D $BC9E Chosen by #R$6FFD, and played by #R$6E18. Each step is a sprite ID,
. followed by the movement and delay. The pictures leave out the playarea, which
. scrolls behind the player.
N $BC9E The player is moving right.
  $BC9E,$02 #CRASHSTEP(#PC,$BC9E,$0D,$0D,$05,$05,$06)
L $BC9E,$02,$0A,$02
  $BCB2,$01 Terminator, with the carousel #N$04 columns to the right.
N $BCB3 The player is moving right, and the terrain ahead is block #N$0B or
. #N$1E.
@ $BCB3 label=CrashSequence_Downhill_RightLonger
  $BCB3,$02 #CRASHSTEP(#PC,$BCB3,$0D,$0D,$05,$06,$0A)
L $BCB3,$02,$11,$02
  $BCD5,$01 Terminator, with the carousel in line with the player.
N $BCD6 The player is moving left.
@ $BCD6 label=CrashSequence_Downhill_Left
  $BCD6,$02 #CRASHSTEP(#PC,$BCD6,$12,$0E,$05,$05,$06)
L $BCD6,$02,$0A,$02
  $BCEA,$01 Terminator, with the carousel #N$04 columns to the left.
N $BCEB The player is moving left, and the terrain ahead is block #N$0A or
. #N$1F.
@ $BCEB label=CrashSequence_Downhill_LeftLonger
  $BCEB,$02 #CRASHSTEP(#PC,$BCEB,$12,$0D,$05,$06,$0A)
L $BCEB,$02,$11,$02
  $BD0D,$01 Terminator, with the carousel in line with the player.
E $BC9E #UDGTABLE(default,centre,centre,centre,centre)
. { =h Moving Right
. | =h Right, Longer
. | =h Moving Left
. | =h Left, Longer }
. { #CRASHANIMATION($BC9E,$0A)
. | #CRASHANIMATION($BCB3,$11)
. | #CRASHANIMATION($BCD6,$0A)
. | #CRASHANIMATION($BCEB,$11) }
. UDGTABLE#

b $BD0E Crash Sequence: Hit Hump
@ $BD0E label=CrashSequence_HitHump_Right
D $BD0E Chosen by #R$6F7D, and played by #R$6E18. Each step is a sprite ID,
. followed by the movement and delay. The pictures leave out the playarea, which
. scrolls behind the player.
N $BD0E The player is moving right.
  $BD0E,$02 #CRASHSTEP(#PC,$BD0E,$0D,$0D,$03,$0A,$04)
L $BD0E,$02,$09,$02
  $BD20,$01 Terminator, with the carousel #N$07 columns to the right.
N $BD21 The player is moving left.
@ $BD21 label=CrashSequence_HitHump_Left
  $BD21,$02 #CRASHSTEP(#PC,$BD21,$12,$09,$03,$0A,$04)
L $BD21,$02,$09,$02
  $BD33,$01 Terminator, with the carousel #N$07 columns to the left.
E $BD0E #UDGTABLE(default,centre,centre)
. { =h Moving Right
. | =h Moving Left }
. { #CRASHANIMATION($BD0E,$09)
. | #CRASHANIMATION($BD21,$09) }
. UDGTABLE#

b $BD34 Crash Sequence: Jump
@ $BD34 label=CrashSequence_Jump
D $BD34 Chosen by #R$6FC0, and played by #R$6E18. Each step is a sprite ID,
. followed by the movement and delay. The pictures leave out the playarea, which
. scrolls behind the player.
N $BD34 The player is moving right, and was too fast.
  $BD34,$02 #CRASHSTEP(#PC,$BD34,$0D,$0A,$01,$06,$06)
L $BD34,$02,$11,$02
  $BD56,$01 Terminator, with the carousel #N$04 columns to the left.
N $BD57 The player is moving right, and was too slow.
  $BD57,$02 #CRASHSTEP(#PC,$BD57,$0D,$0D,$02,$06,$05)
L $BD57,$02,$0F,$02
  $BD75,$01 Terminator, with the carousel #N$05 columns to the right.
N $BD76 The player is moving left, and was too fast.
  $BD76,$02 #CRASHSTEP(#PC,$BD76,$12,$10,$01,$06,$06)
L $BD76,$02,$11,$02
  $BD98,$01 Terminator, with the carousel #N$04 columns to the right.
N $BD99 The player is moving left, and was too slow.
  $BD99,$02 #CRASHSTEP(#PC,$BD99,$12,$0D,$02,$06,$05)
L $BD99,$02,$0F,$02
  $BDB7,$01 Terminator, with the carousel #N$05 columns to the left.
E $BD34 #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right, Too Fast
. | =h Right, Too Slow
. | =h Left, Too Fast
. | =h Left, Too Slow }
. { #CRASHANIMATION($BD34,$11)
. | #CRASHANIMATION($BD57,$0F)
. | #CRASHANIMATION($BD76,$11)
. | #CRASHANIMATION($BD99,$0F) }
. UDGTABLE#

b $BDB8 Crash Sequence: Ice
@ $BDB8 label=CrashSequence_Ice_Right
D $BDB8 Chosen by #R$6F99, and played by #R$6E18. Each step is a sprite ID,
. followed by the movement and delay. The pictures leave out the playarea, which
. scrolls behind the player.
N $BDB8 The player is moving right.
  $BDB8,$02 #CRASHSTEP(#PC,$BDB8,$0D,$0B,$05,$05,$02)
L $BDB8,$02,$07,$02
  $BDC6,$01 Terminator, with the carousel #N$01 column to the right.
N $BDC7 The player is moving left.
@ $BDC7 label=CrashSequence_Ice_Left
  $BDC7,$02 #CRASHSTEP(#PC,$BDC7,$12,$10,$05,$05,$02)
L $BDC7,$02,$07,$02
  $BDD5,$01 Terminator, with the carousel #N$01 column to the left.
E $BDB8 #UDGTABLE(default,centre,centre)
. { =h Moving Right
. | =h Moving Left }
. { #CRASHANIMATION($BDB8,$07)
. | #CRASHANIMATION($BDC7,$07) }
. UDGTABLE#

u $BDD6

g $BE00 Table: Sprite Pointers
@ $BE00 label=Table_SpritePointers
D $BE00 The address of the data for each sprite in #R$C500.
W $BE00,$02 #N((#PC-$BE00)/$02).
L $BE00,$02,$0100
N $C000 Terrain data, which #R$6A27 uses to find the player's sprite ID and how
. they move.
@ $C000 label=Table_PlayerTerrainRecords
B $C000,$0300,$08
N $C300 The movement for the objects, which #R$709D uses in the same way. There
. are #N$08 bytes for each terrain section, one for each position along it.
@ $C300 label=Table_ObjectTerrainRecords
B $C300,$E0,$08

t $C3E0 Messaging: MPH
@ $C3E0 label=Messaging_MPH
  $C3E0,$04 "#STR(#PC,$04,$04)".

b $C3E4 Graphics: Up Arrow Head
@ $C3E4 label=Graphics_UpArrowHead
N $C3E4 #UDGTABLE(default,centre)
. { #UDGARRAY$02,attr=$06,scale=$04,step=$01($786C-$7874-$08)(up-arrow-head) }
. UDGTABLE#
  $C3E4,$01 See #R$786C.
  $C3E5,$01 See #R$7874.

t $C3E6 Messaging: Fuel
@ $C3E6 label=Messaging_Fuel
  $C3E6,$04 "#STR(#PC,$04,$04)".

b $C3EA Graphics: Arrow Middle
@ $C3EA label=Graphics_ArrowMiddle
N $C3EA #UDGTABLE(default,centre)
. { #UDGARRAY$02,attr=$06,scale=$04,step=$01($787C-$7884-$08)(arrow-middle) }
. UDGTABLE#
  $C3EA,$01 See #R$787C.
  $C3EB,$01 See #R$7884.

t $C3EC Messaging: RPM
@ $C3EC label=Messaging_RPM
  $C3EC,$04 "#STR(#PC,$04,$04)".

b $C3F0 Graphics: Down Arrow Head
@ $C3F0 label=Graphics_DownArrowHead
N $C3F0 #UDGTABLE(default,centre)
. { #UDGARRAY$02,attr=$06,scale=$04,step=$01($788C-$7894-$08)(down-arrow-head) }
. UDGTABLE#
  $C3F0,$01 See #R$788C.
  $C3F1,$01 See #R$7894.

t $C3F2 Messaging: Score
@ $C3F2 label=Messaging_Score
  $C3F2,$06 "#STR(#PC,$04,$06)".

t $C3F8 Messaging: Target
@ $C3F8 label=Messaging_Target
  $C3F8,$07 "#STR(#PC,$04,$07)".
  $C3FF,$01

b $C400 Crash Sequence: Jump To Lower Ground
@ $C400 label=CrashSequence_JumpToLowerGround
D $C400 The same as #R$BD34, except that the player lands one row further down.
. Chosen by #R$6FC0 when the terrain ahead is block #N$43 or higher. Each step
. is a sprite ID, followed by the movement and delay. The pictures leave out the
. playarea, which scrolls behind the player.
N $C400 The player is moving right, and was too fast.
  $C400,$02 #CRASHSTEP(#PC,$C400,$0D,$0A,$02,$06,$05)
L $C400,$02,$11,$02
  $C422,$01 Terminator, with the carousel #N$04 columns to the left.
N $C423 The player is moving right, and was too slow.
  $C423,$02 #CRASHSTEP(#PC,$C423,$0D,$0D,$02,$06,$05)
L $C423,$02,$0F,$02
  $C441,$01 Terminator, with the carousel #N$05 columns to the right.
N $C442 The player is moving left, and was too fast.
  $C442,$02 #CRASHSTEP(#PC,$C442,$12,$10,$02,$06,$05)
L $C442,$02,$11,$02
  $C464,$01 Terminator, with the carousel #N$04 columns to the right.
N $C465 The player is moving left, and was too slow.
  $C465,$02 #CRASHSTEP(#PC,$C465,$12,$0D,$02,$06,$05)
L $C465,$02,$0F,$02
  $C483,$01 Terminator, with the carousel #N$05 columns to the left.
E $C400 #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right, Too Fast
. | =h Right, Too Slow
. | =h Left, Too Fast
. | =h Left, Too Slow }
. { #CRASHANIMATION($C400,$11)
. | #CRASHANIMATION($C423,$0F)
. | #CRASHANIMATION($C442,$11)
. | #CRASHANIMATION($C465,$0F) }
. UDGTABLE#

u $C484

b $C500 Sprite Animation Data
@ $C500 label=SpriteAnimationData
N $C500 Sprite #N($01), Frame #N$01.
  $C500,$02 X/ Y position offsets.
  $C502,$08 #UDGTABLE(default,centre)
. { #UDGARRAY$01,attr=$07,scale=$04,step=$01((#PC)-(#PC+$08)-$08)(graphic-(#PC)) }
. UDGTABLE#
  $C50A,$01 Frame #N$01 terminator.
N $C50B Sprite #N($01), Frame #N$02 ($04 bytes).
  $C50B,$02 X/ Y position offsets.
  $C50D,$02 Pixel/ control data.
  $C50F,$01 Animation sequence terminator.
  $C510,$01 Animation sequence terminator.
N $C511 Sprite #N($03), Frame #N$01 ($04 bytes).
  $C511,$02 X/ Y position offsets.
  $C513,$02 Pixel/ control data.
  $C515,$01 Frame #N$01 terminator.
  $C516,$01 Animation sequence terminator.
N $C517 Sprite #N($04), Frame #N$01.
  $C517,$02 X/ Y position offsets.
  $C519,$08 #UDGTABLE(default,centre)
. { #UDGARRAY$01,attr=$07,scale=$04,step=$01((#PC)-(#PC+$08)-$08)(graphic-(#PC)) }
. UDGTABLE#
  $C521,$01 Frame #N$01 terminator.
N $C522 Sprite #N($04), Frame #N$02.
  $C522,$02 X/ Y position offsets.
  $C524,$08 Pixel data (2 character rows × 4 bytes each).
  $C52C,$01 Frame #N$02 terminator.
  $C52D,$01 Animation sequence terminator.
N $C52E Sprite #N($05), Frame #N$01 ($12 bytes).
  $C52E,$02 X/ Y position offsets.
  $C530,$10 Pixel/ control data.
  $C540,$01 Frame #N$01 terminator.
N $C541 Sprite #N($05), Frame #N$02 (control byte).
  $C541,$01 Control data.
  $C542,$01 Frame #N$02 terminator.
N $C543 Sprite #N($05), Frame #N$03 (position only).
  $C543,$02 X/ Y position offsets.
  $C545,$01 Animation sequence terminator.
N $C546 Sprite #N($06), Frame #N$01 ($05 bytes).
  $C546,$02 X/ Y position offsets.
  $C548,$03 Pixel/ control data.
  $C54B,$01 Frame #N$01 terminator.
  $C54C,$01 Animation sequence terminator.
N $C54D Sprite #N($07), Frame #N$01 ($12 bytes).
  $C54D,$02 X/ Y position offsets.
  $C54F,$10 Pixel/ control data.
  $C55F,$01 Frame #N$01 terminator.
N $C560 Sprite #N($07), Frame #N$02 (control byte).
  $C560,$01 Control data.
  $C561,$01 Frame #N$02 terminator.
N $C562 Sprite #N($07), Frame #N$03 ($10 bytes).
  $C562,$02 X/ Y position offsets.
  $C564,$0E Pixel/ control data.
  $C572,$01 Frame #N$03 terminator.
  $C573,$01 Animation sequence terminator.
N $C574 Sprite #N($08), Frame #N$01 ($0B bytes).
  $C574,$02 X/ Y position offsets.
  $C576,$09 Pixel/ control data.
  $C57F,$01 Frame #N$01 terminator.
N $C580 Sprite #N($08), Frame #N$02 (control byte).
  $C580,$01 Control data.
  $C581,$01 Frame #N$02 terminator.
N $C582 Sprite #N($08), Frame #N$03 (control byte).
  $C582,$01 Control data.
  $C583,$01 Animation sequence terminator.
N $C584 Sprite #N($09), Frame #N$01 ($07 bytes).
  $C584,$02 X/ Y position offsets.
  $C586,$05 Pixel/ control data.
  $C58B,$01 Animation sequence terminator.
  $C58C,$01 Animation sequence terminator.
  $C58D,$01 Animation sequence terminator.
N $C58E Sprite #N($0C), Frame #N$01 ($04 bytes).
  $C58E,$02 X/ Y position offsets.
  $C590,$02 Pixel/ control data.
  $C592,$01 Frame #N$01 terminator.
  $C593,$01 Animation sequence terminator.
N $C594 Sprite #N($0D), Frame #N$01 ($12 bytes).
  $C594,$02 X/ Y position offsets.
  $C596,$10 Pixel/ control data.
  $C5A6,$01 Frame #N$01 terminator.
N $C5A7 Sprite #N($0D), Frame #N$02 (control byte).
  $C5A7,$01 Control data.
  $C5A8,$01 Frame #N$02 terminator.
N $C5A9 Sprite #N($0D), Frame #N$03 ($18 bytes).
  $C5A9,$02 X/ Y position offsets.
  $C5AB,$16 Pixel/ control data.
  $C5C1,$01 Frame #N$03 terminator.
N $C5C2 Sprite #N($0D), Frame #N$04 ($09 bytes).
  $C5C2,$02 X/ Y position offsets.
  $C5C4,$07 Pixel/ control data.
  $C5CB,$01 Animation sequence terminator.
N $C5CC Sprite #N($0E), Frame #N$01 ($04 bytes).
  $C5CC,$02 X/ Y position offsets.
  $C5CE,$02 Pixel/ control data.
  $C5D0,$01 Animation sequence terminator.
N $C5D1 Sprite #N($0F), Frame #N$01 ($06 bytes).
  $C5D1,$02 X/ Y position offsets.
  $C5D3,$04 Pixel/ control data.
  $C5D7,$01 Animation sequence terminator.
  $C5D8,$01 Animation sequence terminator.
N $C5D9 Sprite #N($11), Frame #N$01 ($03 bytes).
  $C5D9,$02 X/ Y position offsets.
  $C5DB,$01 Pixel/ control data.
  $C5DC,$01 Frame #N$01 terminator.
  $C5DD,$01 Animation sequence terminator.
N $C5DE Sprite #N($12), Frame #N$01.
  $C5DE,$02 X/ Y position offsets.
  $C5E0,$08 Pixel data (2 character rows × 4 bytes each).
  $C5E8,$01 Frame #N$01 terminator.
N $C5E9 Sprite #N($12), Frame #N$02 ($1A bytes).
  $C5E9,$02 X/ Y position offsets.
  $C5EB,$18 Pixel/ control data.
  $C603,$01 Frame #N$02 terminator.
N $C604 Sprite #N($12), Frame #N$03 ($17 bytes).
  $C604,$02 X/ Y position offsets.
  $C606,$15 Pixel/ control data.
  $C61B,$01 Animation sequence terminator.
N $C61C Sprite #N($13), Frame #N$01 (position only).
  $C61C,$02 X/ Y position offsets.
  $C61E,$01 Frame #N$01 terminator.
  $C61F,$01 Animation sequence terminator.
N $C620 Sprite #N($14), Frame #N$01.
  $C620,$02 X/ Y position offsets.
  $C622,$08 Pixel data (2 character rows × 4 bytes each).
  $C62A,$01 Frame #N$01 terminator.
N $C62B Sprite #N($14), Frame #N$02 ($1A bytes).
  $C62B,$02 X/ Y position offsets.
  $C62D,$18 Pixel/ control data.
  $C645,$01 Frame #N$02 terminator.
N $C646 Sprite #N($14), Frame #N$03.
  $C646,$02 X/ Y position offsets.
  $C648,$08 Pixel data (2 character rows × 4 bytes each).
  $C650,$01 Animation sequence terminator.
N $C651 Sprite #N($15), Frame #N$01 ($0F bytes).
  $C651,$02 X/ Y position offsets.
  $C653,$0D Pixel/ control data.
  $C660,$01 Frame #N$01 terminator.
  $C661,$01 Animation sequence terminator.
N $C662 Sprite #N($16), Frame #N$01 (control byte).
  $C662,$01 Control data.
  $C663,$01 Frame #N$01 terminator.
N $C664 Sprite #N($16), Frame #N$02 ($10 bytes).
  $C664,$02 X/ Y position offsets.
  $C666,$0E Pixel/ control data.
  $C674,$01 Frame #N$02 terminator.
N $C675 Sprite #N($16), Frame #N$03 ($12 bytes).
  $C675,$02 X/ Y position offsets.
  $C677,$10 Pixel/ control data.
  $C687,$01 Frame #N$03 terminator.
N $C688 Sprite #N($16), Frame #N$04 (control byte).
  $C688,$01 Control data.
  $C689,$01 Frame #N$04 terminator.
N $C68A Sprite #N($16), Frame #N$05 ($18 bytes).
  $C68A,$02 X/ Y position offsets.
  $C68C,$16 Pixel/ control data.
  $C6A2,$01 Frame #N$05 terminator.
  $C6A3,$01 Animation sequence terminator.
N $C6A4 Sprite #N($17), Frame #N$01 (control byte).
  $C6A4,$01 Control data.
  $C6A5,$01 Frame #N$01 terminator.
N $C6A6 Sprite #N($17), Frame #N$02 ($10 bytes).
  $C6A6,$02 X/ Y position offsets.
  $C6A8,$0E Pixel/ control data.
  $C6B6,$01 Frame #N$02 terminator.
N $C6B7 Sprite #N($17), Frame #N$03 ($12 bytes).
  $C6B7,$02 X/ Y position offsets.
  $C6B9,$10 Pixel/ control data.
  $C6C9,$01 Frame #N$03 terminator.
N $C6CA Sprite #N($17), Frame #N$04 ($1A bytes).
  $C6CA,$02 X/ Y position offsets.
  $C6CC,$18 Pixel/ control data.
  $C6E4,$01 Frame #N$04 terminator.
N $C6E5 Sprite #N($17), Frame #N$05 ($04 bytes).
  $C6E5,$02 X/ Y position offsets.
  $C6E7,$02 Pixel/ control data.
  $C6E9,$01 Animation sequence terminator.
  $C6EA,$01 Animation sequence terminator.
  $C6EB,$01 Animation sequence terminator.
N $C6EC Sprite #N($1A), Frame #N$01 ($03 bytes).
  $C6EC,$02 X/ Y position offsets.
  $C6EE,$01 Pixel/ control data.
  $C6EF,$01 Frame #N$01 terminator.
  $C6F0,$01 Animation sequence terminator.
N $C6F1 Sprite #N($1B), Frame #N$01 (control byte).
  $C6F1,$01 Control data.
  $C6F2,$01 Frame #N$01 terminator.
N $C6F3 Sprite #N($1B), Frame #N$02 ($10 bytes).
  $C6F3,$02 X/ Y position offsets.
  $C6F5,$0E Pixel/ control data.
  $C703,$01 Frame #N$02 terminator.
N $C704 Sprite #N($1B), Frame #N$03 (control byte).
  $C704,$01 Control data.
  $C705,$01 Frame #N$03 terminator.
N $C706 Sprite #N($1B), Frame #N$04 ($10 bytes).
  $C706,$02 X/ Y position offsets.
  $C708,$0E Pixel/ control data.
  $C716,$01 Frame #N$04 terminator.
N $C717 Sprite #N($1B), Frame #N$05 (control byte).
  $C717,$01 Control data.
  $C718,$01 Frame #N$05 terminator.
N $C719 Sprite #N($1B), Frame #N$06 ($18 bytes).
  $C719,$02 X/ Y position offsets.
  $C71B,$16 Pixel/ control data.
  $C731,$01 Frame #N$06 terminator.
N $C732 Sprite #N($1B), Frame #N$07 (control byte).
  $C732,$01 Control data.
  $C733,$01 Frame #N$07 terminator.
N $C734 Sprite #N($1B), Frame #N$08 (position only).
  $C734,$02 X/ Y position offsets.
  $C736,$01 Animation sequence terminator.
  $C737,$01 Animation sequence terminator.
  $C738,$01 Animation sequence terminator.
N $C739 Sprite #N($1E), Frame #N$01 (control byte).
  $C739,$01 Control data.
  $C73A,$01 Animation sequence terminator.
  $C73B,$01 Animation sequence terminator.
  $C73C,$01 Frame #N$01 terminator.
  $C73D,$01 Animation sequence terminator.
N $C73E Sprite #N($21), Frame #N$01 (control byte).
  $C73E,$01 Control data.
  $C73F,$01 Frame #N$01 terminator.
N $C740 Sprite #N($21), Frame #N$02 ($10 bytes).
  $C740,$10 #UDGTABLE(default,centre)
. { #UDGARRAY$01,attr=$07,scale=$04,step=$01($C740-$C748-$08)(player-01) }
. UDGTABLE#
  $C750,$01 Frame #N$02 terminator.
N $C751 Sprite #N($21), Frame #N$03 (control byte).
  $C751,$01 Control data.
  $C752,$01 Frame #N$03 terminator.
N $C753 Sprite #N($21), Frame #N$04 ($10 bytes).
  $C753,$10 #UDGTABLE(default,centre)
. { #UDGARRAY$01,attr=$07,scale=$04,step=$01($C753-$C75B-$08)(player-02) }
. UDGTABLE#
  $C763,$01 Frame #N$04 terminator.
N $C764 Sprite #N($22), Frame #N$02 (control byte).
  $C764,$01 Control data.
  $C765,$01 Frame #N$02 terminator.
N $C766 Sprite #N($22), Frame #N$03 ($10 bytes).
  $C766,$10 #UDGTABLE(default,centre)
. { #UDGARRAY$01,attr=$07,scale=$04,step=$01($C766-$C76E-$08)(player-03) }
. UDGTABLE#
  $C776,$01 Frame #N$03 terminator.
N $C777 Sprite #N($22), Frame #N$04 ($0A bytes).
  $C777,$0A #UDGTABLE(default,centre)
. { #UDGARRAY$01,attr=$07,scale=$04,step=$01($C777-$C77F-$08){$00,$00,$20,$28}(player-04) }
. UDGTABLE#
  $C781,$01 Frame #N$04 terminator.
  $C782,$01 Animation sequence terminator.
N $C783 Sprite #N($27), Frame #N$01 (control byte).
  $C783,$01 Control data.
  $C784,$01 Frame #N$01 terminator.
N $C785 Sprite #N($27), Frame #N$02 ($10 bytes).
  $C785,$10 #UDGTABLE(default,centre)
. { #UDGARRAY$01,attr=$07,scale=$04,step=$01($C785-$C78D-$08)(graphic-32) }
. UDGTABLE#
  $C795,$01 Frame #N$02 terminator.
N $C796 Sprite #N($27), Frame #N$03 ($1A bytes).
  $C796,$1A #UDGTABLE(default,centre)
. { #UDGARRAY$01,attr=$07,scale=$04,step=$01($C796-$C7AE-$08){$00,$00,$20,$68}(graphic-33) }
. UDGTABLE#
  $C7B0,$01 Frame #N$03 terminator.
N $C7B1 Sprite #N($29), Frame #N$02 (control byte).
  $C7B1,$01 Control data.
  $C7B2,$01 Frame #N$02 terminator.
  $C7B3,$01 Animation sequence terminator.
N $C7B4 Sprite #N($2A), Frame #N$01 ($0F bytes).
  $C7B4,$02 X/ Y position offsets.
  $C7B6,$0D Pixel/ control data.
  $C7C3,$01 Frame #N$01 terminator.
N $C7C4 Sprite #N($2A), Frame #N$02 (control byte).
  $C7C4,$01 Control data.
  $C7C5,$01 Frame #N$02 terminator.
N $C7C6 Sprite #N($2A), Frame #N$03 ($06 bytes).
  $C7C6,$02 X/ Y position offsets.
  $C7C8,$04 Pixel/ control data.
  $C7CC,$01 Animation sequence terminator.
N $C7CD Sprite #N($2B), Frame #N$01 ($03 bytes).
  $C7CD,$02 X/ Y position offsets.
  $C7CF,$01 Pixel/ control data.
  $C7D0,$01 Animation sequence terminator.
N $C7D1 Sprite #N($2C), Frame #N$01 ($05 bytes).
  $C7D1,$02 X/ Y position offsets.
  $C7D3,$03 Pixel/ control data.
  $C7D6,$01 Frame #N$01 terminator.
  $C7D7,$01 Animation sequence terminator.
N $C7D8 Sprite #N($2D), Frame #N$01 (control byte).
  $C7D8,$01 Control data.
  $C7D9,$01 Frame #N$01 terminator.
N $C7DA Sprite #N($2D), Frame #N$02 ($10 bytes).
  $C7DA,$02 X/ Y position offsets.
  $C7DC,$0E Pixel/ control data.
  $C7EA,$01 Frame #N$02 terminator.
N $C7EB Sprite #N($2D), Frame #N$03 ($18 bytes).
  $C7EB,$02 X/ Y position offsets.
  $C7ED,$16 Pixel/ control data.
  $C803,$01 Animation sequence terminator.
N $C804 Sprite #N($2E), Frame #N$01 (control byte).
  $C804,$01 Control data.
  $C805,$01 Frame #N$01 terminator.
N $C806 Sprite #N($2E), Frame #N$02 (control byte).
  $C806,$01 Control data.
  $C807,$01 Frame #N$02 terminator.
N $C808 Sprite #N($2E), Frame #N$03 ($10 bytes).
  $C808,$02 X/ Y position offsets.
  $C80A,$0E Pixel/ control data.
  $C818,$01 Frame #N$03 terminator.
N $C819 Sprite #N($2E), Frame #N$04 (control byte).
  $C819,$01 Control data.
  $C81A,$01 Frame #N$04 terminator.
N $C81B Sprite #N($2E), Frame #N$05 ($04 bytes).
  $C81B,$02 X/ Y position offsets.
  $C81D,$02 Pixel/ control data.
  $C81F,$01 Animation sequence terminator.
  $C820,$01 Animation sequence terminator.
  $C821,$01 Animation sequence terminator.
N $C822 Sprite #N($31), Frame #N$01 (control byte).
  $C822,$01 Control data.
  $C823,$01 Frame #N$01 terminator.
  $C824,$01 Animation sequence terminator.
N $C825 Sprite #N($32), Frame #N$01 (control byte).
  $C825,$01 Control data.
  $C826,$01 Frame #N$01 terminator.
N $C827 Sprite #N($32), Frame #N$02 ($10 bytes).
  $C827,$02 X/ Y position offsets.
  $C829,$0E Pixel/ control data.
  $C837,$01 Frame #N$02 terminator.
N $C838 Sprite #N($32), Frame #N$03 ($14 bytes).
  $C838,$02 X/ Y position offsets.
  $C83A,$12 Pixel/ control data.
  $C84C,$01 Animation sequence terminator.
N $C84D Sprite #N($33), Frame #N$01 ($03 bytes).
  $C84D,$02 X/ Y position offsets.
  $C84F,$01 Pixel/ control data.
  $C850,$01 Animation sequence terminator.
N $C851 Sprite #N($34), Frame #N$01 (control byte).
  $C851,$01 Control data.
  $C852,$01 Frame #N$01 terminator.
N $C853 Sprite #N($34), Frame #N$02 ($12 bytes).
  $C853,$02 X/ Y position offsets.
  $C855,$10 Pixel/ control data.
  $C865,$01 Frame #N$02 terminator.
  $C866,$01 Animation sequence terminator.
N $C867 Sprite #N($35), Frame #N$01 ($1A bytes).
  $C867,$02 X/ Y position offsets.
  $C869,$18 Pixel/ control data.
  $C881,$01 Frame #N$01 terminator.
N $C882 Sprite #N($35), Frame #N$02 ($18 bytes).
  $C882,$02 X/ Y position offsets.
  $C884,$16 Pixel/ control data.
  $C89A,$01 Animation sequence terminator.
N $C89B Sprite #N($36), Frame #N$01 (control byte).
  $C89B,$01 Control data.
  $C89C,$01 Frame #N$01 terminator.
N $C89D Sprite #N($36), Frame #N$02 ($0E bytes).
  $C89D,$02 X/ Y position offsets.
  $C89F,$0C Pixel/ control data.
  $C8AB,$01 Animation sequence terminator.
N $C8AC Sprite #N($37), Frame #N$01 ($03 bytes).
  $C8AC,$02 X/ Y position offsets.
  $C8AE,$01 Pixel/ control data.
  $C8AF,$01 Frame #N$01 terminator.
  $C8B0,$01 Animation sequence terminator.
N $C8B1 Sprite #N($38), Frame #N$01 ($1A bytes).
  $C8B1,$02 X/ Y position offsets.
  $C8B3,$18 Pixel/ control data.
  $C8CB,$01 Frame #N$01 terminator.
N $C8CC Sprite #N($38), Frame #N$02 ($14 bytes).
  $C8CC,$02 X/ Y position offsets.
  $C8CE,$12 Pixel/ control data.
  $C8E0,$01 Animation sequence terminator.
N $C8E1 Sprite #N($39), Frame #N$01 ($03 bytes).
  $C8E1,$02 X/ Y position offsets.
  $C8E3,$01 Pixel/ control data.
  $C8E4,$01 Animation sequence terminator.
N $C8E5 Sprite #N($3A), Frame #N$01 (control byte).
  $C8E5,$01 Control data.
  $C8E6,$01 Frame #N$01 terminator.
N $C8E7 Sprite #N($3A), Frame #N$02 ($12 bytes).
  $C8E7,$02 X/ Y position offsets.
  $C8E9,$10 Pixel/ control data.
  $C8F9,$01 Frame #N$02 terminator.
  $C8FA,$01 Animation sequence terminator.
N $C8FB Sprite #N($3B), Frame #N$01 ($1A bytes).
  $C8FB,$02 X/ Y position offsets.
  $C8FD,$18 Pixel/ control data.
  $C915,$01 Frame #N$01 terminator.
N $C916 Sprite #N($3B), Frame #N$02 ($11 bytes).
  $C916,$02 X/ Y position offsets.
  $C918,$0F Pixel/ control data.
  $C927,$01 Animation sequence terminator.
  $C928,$01 Animation sequence terminator.
  $C929,$01 Animation sequence terminator.
  $C92A,$01 Animation sequence terminator.
N $C92B Sprite #N($3F), Frame #N$01 ($03 bytes).
  $C92B,$02 X/ Y position offsets.
  $C92D,$01 Pixel/ control data.
  $C92E,$01 Animation sequence terminator.
N $C92F Sprite #N($40), Frame #N$01 (control byte).
  $C92F,$01 Control data.
  $C930,$01 Frame #N$01 terminator.
N $C931 Sprite #N($40), Frame #N$02 ($06 bytes).
  $C931,$02 X/ Y position offsets.
  $C933,$04 Pixel/ control data.
  $C937,$01 Animation sequence terminator.
  $C938,$01 Animation sequence terminator.
  $C939,$01 Animation sequence terminator.
N $C93A Sprite #N($43), Frame #N$01 (control byte).
  $C93A,$01 Control data.
  $C93B,$01 Frame #N$01 terminator.
  $C93C,$01 Animation sequence terminator.
  $C93D,$01 Frame #N$01 terminator.
N $C93E Sprite #N($44), Frame #N$02 ($11 bytes).
  $C93E,$02 X/ Y position offsets.
  $C940,$0F Pixel/ control data.
  $C94F,$01 Frame #N$02 terminator.
N $C950 Sprite #N($44), Frame #N$03 (control byte).
  $C950,$01 Control data.
  $C951,$01 Frame #N$03 terminator.
N $C952 Sprite #N($44), Frame #N$04 ($18 bytes).
  $C952,$02 X/ Y position offsets.
  $C954,$16 Pixel/ control data.
  $C96A,$01 Frame #N$04 terminator.
N $C96B Sprite #N($44), Frame #N$05 ($0B bytes).
  $C96B,$02 X/ Y position offsets.
  $C96D,$09 Pixel/ control data.
  $C976,$01 Animation sequence terminator.
  $C977,$01 Animation sequence terminator.
  $C978,$01 Animation sequence terminator.
  $C979,$01 Animation sequence terminator.
N $C97A Sprite #N($48), Frame #N$01 ($05 bytes).
  $C97A,$02 X/ Y position offsets.
  $C97C,$03 Pixel/ control data.
  $C97F,$01 Animation sequence terminator.
N $C980 Sprite #N($49), Frame #N$01 ($03 bytes).
  $C980,$02 X/ Y position offsets.
  $C982,$01 Pixel/ control data.
  $C983,$01 Animation sequence terminator.
N $C984 Sprite #N($4A), Frame #N$01 (control byte).
  $C984,$01 Control data.
  $C985,$01 Frame #N$01 terminator.
  $C986,$01 Animation sequence terminator.
N $C987 Sprite #N($4B), Frame #N$01.
  $C987,$02 X/ Y position offsets.
  $C989,$08 Pixel data (2 character rows × 4 bytes each).
  $C991,$01 Frame #N$01 terminator.
  $C992,$01 Frame #N$02 terminator.
N $C993 Sprite #N($4B), Frame #N$03 ($09 bytes).
  $C993,$02 X/ Y position offsets.
  $C995,$07 Pixel/ control data.
  $C99C,$01 Frame #N$03 terminator.
  $C99D,$01 Animation sequence terminator.
N $C99E Sprite #N($4C), Frame #N$01.
  $C99E,$02 X/ Y position offsets.
  $C9A0,$08 Pixel data (2 character rows × 4 bytes each).
  $C9A8,$01 Frame #N$01 terminator.
  $C9A9,$01 Frame #N$02 terminator.
N $C9AA Sprite #N($4C), Frame #N$03 ($09 bytes).
  $C9AA,$02 X/ Y position offsets.
  $C9AC,$07 Pixel/ control data.
  $C9B3,$01 Frame #N$03 terminator.
  $C9B4,$01 Animation sequence terminator.
N $C9B5 Sprite #N($4D), Frame #N$01 ($12 bytes).
  $C9B5,$02 X/ Y position offsets.
  $C9B7,$10 Pixel/ control data.
  $C9C7,$01 Frame #N$01 terminator.
  $C9C8,$01 Frame #N$02 terminator.
  $C9C9,$01 Frame #N$03 terminator.
N $C9CA Sprite #N($4D), Frame #N$04 ($08 bytes).
  $C9CA,$02 X/ Y position offsets.
  $C9CC,$06 Pixel/ control data.
  $C9D2,$01 Frame #N$04 terminator.
  $C9D3,$01 Animation sequence terminator.
N $C9D4 Sprite #N($4E), Frame #N$01.
  $C9D4,$02 X/ Y position offsets.
  $C9D6,$08 Pixel data (2 character rows × 4 bytes each).
  $C9DE,$01 Animation sequence terminator.
N $C9DF Sprite #N($4F), Frame #N$01 (position only).
  $C9DF,$02 X/ Y position offsets.
  $C9E1,$01 Animation sequence terminator.
N $C9E2 Sprite #N($50), Frame #N$01 ($04 bytes).
  $C9E2,$02 X/ Y position offsets.
  $C9E4,$02 Pixel/ control data.
  $C9E6,$01 Frame #N$01 terminator.
  $C9E7,$01 Frame #N$02 terminator.
  $C9E8,$01 Frame #N$03 terminator.
N $C9E9 Sprite #N($50), Frame #N$04 ($10 bytes).
  $C9E9,$02 X/ Y position offsets.
  $C9EB,$0E Pixel/ control data.
  $C9F9,$01 Frame #N$04 terminator.
  $C9FA,$01 Animation sequence terminator.
N $C9FB Sprite #N($51), Frame #N$01 ($0B bytes).
  $C9FB,$02 X/ Y position offsets.
  $C9FD,$09 Pixel/ control data.
  $CA06,$01 Frame #N$01 terminator.
  $CA07,$01 Frame #N$02 terminator.
  $CA08,$01 Frame #N$03 terminator.
N $CA09 Sprite #N($51), Frame #N$04 ($10 bytes).
  $CA09,$02 X/ Y position offsets.
  $CA0B,$0E Pixel/ control data.
  $CA19,$01 Frame #N$04 terminator.
  $CA1A,$01 Animation sequence terminator.
N $CA1B Sprite #N($52), Frame #N$01 ($0B bytes).
  $CA1B,$02 X/ Y position offsets.
  $CA1D,$09 Pixel/ control data.
  $CA26,$01 Animation sequence terminator.
  $CA27,$01 Animation sequence terminator.
  $CA28,$01 Animation sequence terminator.
N $CA29 Sprite #N($55), Frame #N$01 ($04 bytes).
  $CA29,$02 X/ Y position offsets.
  $CA2B,$02 Pixel/ control data.
  $CA2D,$01 Frame #N$01 terminator.
  $CA2E,$01 Frame #N$02 terminator.
  $CA2F,$01 Frame #N$03 terminator.
N $CA30 Sprite #N($55), Frame #N$04 ($18 bytes).
  $CA30,$02 X/ Y position offsets.
  $CA32,$16 Pixel/ control data.
  $CA48,$01 Frame #N$04 terminator.
  $CA49,$01 Frame #N$05 terminator.
N $CA4A Sprite #N($55), Frame #N$06 ($19 bytes).
  $CA4A,$02 X/ Y position offsets.
  $CA4C,$17 Pixel/ control data.
  $CA63,$01 Frame #N$06 terminator.
  $CA64,$01 Animation sequence terminator.
N $CA65 Sprite #N($56), Frame #N$01.
  $CA65,$02 X/ Y position offsets.
  $CA67,$08 Pixel data (2 character rows × 4 bytes each).
  $CA6F,$01 Frame #N$01 terminator.
  $CA70,$01 Frame #N$02 terminator.
N $CA71 Sprite #N($56), Frame #N$03 ($19 bytes).
  $CA71,$02 X/ Y position offsets.
  $CA73,$17 Pixel/ control data.
  $CA8A,$01 Frame #N$03 terminator.
  $CA8B,$01 Frame #N$04 terminator.
N $CA8C Sprite #N($56), Frame #N$05 ($19 bytes).
  $CA8C,$02 X/ Y position offsets.
  $CA8E,$17 Pixel/ control data.
  $CAA5,$01 Frame #N$05 terminator.
  $CAA6,$01 Animation sequence terminator.
N $CAA7 Sprite #N($57), Frame #N$01.
  $CAA7,$02 X/ Y position offsets.
  $CAA9,$08 Pixel data (2 character rows × 4 bytes each).
  $CAB1,$01 Frame #N$01 terminator.
  $CAB2,$01 Frame #N$02 terminator.
N $CAB3 Sprite #N($57), Frame #N$03 ($10 bytes).
  $CAB3,$02 X/ Y position offsets.
  $CAB5,$0E Pixel/ control data.
  $CAC3,$01 Animation sequence terminator.
  $CAC4,$01 Animation sequence terminator.
  $CAC5,$01 Animation sequence terminator.
N $CAC6 Sprite #N($5A), Frame #N$01 ($06 bytes).
  $CAC6,$02 X/ Y position offsets.
  $CAC8,$04 Pixel/ control data.
  $CACC,$01 Frame #N$01 terminator.
  $CACD,$01 Frame #N$02 terminator.
N $CACE Sprite #N($5A), Frame #N$03 ($19 bytes).
  $CACE,$02 X/ Y position offsets.
  $CAD0,$17 Pixel/ control data.
  $CAE7,$01 Frame #N$03 terminator.
  $CAE8,$01 Animation sequence terminator.
N $CAE9 Sprite #N($5B), Frame #N$01 (control byte).
  $CAE9,$01 Control data.
  $CAEA,$01 Frame #N$01 terminator.
N $CAEB Sprite #N($5B), Frame #N$02 ($07 bytes).
  $CAEB,$02 X/ Y position offsets.
  $CAED,$05 Pixel/ control data.
  $CAF2,$01 Animation sequence terminator.
N $CAF3 Sprite #N($5C), Frame #N$01 ($08 bytes).
  $CAF3,$02 X/ Y position offsets.
  $CAF5,$06 Pixel/ control data.
  $CAFB,$01 Frame #N$01 terminator.
  $CAFC,$01 Frame #N$02 terminator.
N $CAFD Sprite #N($5C), Frame #N$03 ($0C bytes).
  $CAFD,$02 X/ Y position offsets.
  $CAFF,$0A Pixel/ control data.
  $CB09,$01 Animation sequence terminator.
N $CB0A Sprite #N($5D), Frame #N$01 ($04 bytes).
  $CB0A,$02 X/ Y position offsets.
  $CB0C,$02 Pixel/ control data.
  $CB0E,$01 Frame #N$01 terminator.
  $CB0F,$01 Frame #N$02 terminator.
  $CB10,$01 Frame #N$03 terminator.
N $CB11 Sprite #N($5D), Frame #N$04 ($03 bytes).
  $CB11,$02 X/ Y position offsets.
  $CB13,$01 Pixel/ control data.
  $CB14,$01 Animation sequence terminator.
N $CB15 Sprite #N($5E), Frame #N$01 ($05 bytes).
  $CB15,$02 X/ Y position offsets.
  $CB17,$03 Pixel/ control data.
  $CB1A,$01 Animation sequence terminator.
  $CB1B,$01 Animation sequence terminator.
N $CB1C Sprite #N($60), Frame #N$01 ($0D bytes).
  $CB1C,$02 X/ Y position offsets.
  $CB1E,$0B Pixel/ control data.
  $CB29,$01 Frame #N$01 terminator.
  $CB2A,$01 Animation sequence terminator.
N $CB2B Sprite #N($61), Frame #N$01 (control byte).
  $CB2B,$01 Control data.
  $CB2C,$01 Frame #N$01 terminator.
N $CB2D Sprite #N($61), Frame #N$02 ($08 bytes).
  $CB2D,$02 X/ Y position offsets.
  $CB2F,$06 Pixel/ control data.
  $CB35,$01 Animation sequence terminator.
N $CB36 Sprite #N($62), Frame #N$01 ($07 bytes).
  $CB36,$02 X/ Y position offsets.
  $CB38,$05 Pixel/ control data.
  $CB3D,$01 Frame #N$01 terminator.
  $CB3E,$01 Frame #N$02 terminator.
N $CB3F Sprite #N($62), Frame #N$03 ($11 bytes).
  $CB3F,$02 X/ Y position offsets.
  $CB41,$0F Pixel/ control data.
  $CB50,$01 Frame #N$03 terminator.
  $CB51,$01 Frame #N$04 terminator.
N $CB52 Sprite #N($62), Frame #N$05 ($10 bytes).
  $CB52,$02 X/ Y position offsets.
  $CB54,$0E Pixel/ control data.
  $CB62,$01 Animation sequence terminator.
  $CB63,$01 Animation sequence terminator.
N $CB64 Sprite #N($64), Frame #N$01 ($07 bytes).
  $CB64,$02 X/ Y position offsets.
  $CB66,$05 Pixel/ control data.
  $CB6B,$01 Frame #N$01 terminator.
  $CB6C,$01 Frame #N$02 terminator.
N $CB6D Sprite #N($64), Frame #N$03 ($09 bytes).
  $CB6D,$02 X/ Y position offsets.
  $CB6F,$07 Pixel/ control data.
  $CB76,$01 Frame #N$03 terminator.
  $CB77,$01 Animation sequence terminator.
N $CB78 Sprite #N($65), Frame #N$01 (control byte).
  $CB78,$01 Control data.
  $CB79,$01 Frame #N$01 terminator.
N $CB7A Sprite #N($65), Frame #N$02 ($10 bytes).
  $CB7A,$02 X/ Y position offsets.
  $CB7C,$0E Pixel/ control data.
  $CB8A,$01 Frame #N$02 terminator.
  $CB8B,$01 Frame #N$03 terminator.
  $CB8C,$01 Frame #N$04 terminator.
N $CB8D Sprite #N($65), Frame #N$05 ($10 bytes).
  $CB8D,$02 X/ Y position offsets.
  $CB8F,$0E Pixel/ control data.
  $CB9D,$01 Frame #N$05 terminator.
  $CB9E,$01 Frame #N$06 terminator.
  $CB9F,$01 Frame #N$07 terminator.
N $CBA0 Sprite #N($65), Frame #N$08 ($0D bytes).
  $CBA0,$02 X/ Y position offsets.
  $CBA2,$0B Pixel/ control data.
  $CBAD,$01 Animation sequence terminator.
N $CBAE Sprite #N($66), Frame #N$01.
  $CBAE,$02 X/ Y position offsets.
  $CBB0,$08 Pixel data (2 character rows × 4 bytes each).
  $CBB8,$01 Frame #N$01 terminator.
  $CBB9,$01 Frame #N$02 terminator.
  $CBBA,$01 Frame #N$03 terminator.
N $CBBB Sprite #N($66), Frame #N$04 ($08 bytes).
  $CBBB,$02 X/ Y position offsets.
  $CBBD,$06 Pixel/ control data.
  $CBC3,$01 Frame #N$04 terminator.
  $CBC4,$01 Animation sequence terminator.
N $CBC5 Sprite #N($67), Frame #N$01 (control byte).
  $CBC5,$01 Control data.
  $CBC6,$01 Frame #N$01 terminator.
N $CBC7 Sprite #N($67), Frame #N$02 ($10 bytes).
  $CBC7,$02 X/ Y position offsets.
  $CBC9,$0E Pixel/ control data.
  $CBD7,$01 Frame #N$02 terminator.
  $CBD8,$01 Frame #N$03 terminator.
  $CBD9,$01 Frame #N$04 terminator.
N $CBDA Sprite #N($67), Frame #N$05 ($10 bytes).
  $CBDA,$02 X/ Y position offsets.
  $CBDC,$0E Pixel/ control data.
  $CBEA,$01 Frame #N$05 terminator.
  $CBEB,$01 Frame #N$06 terminator.
  $CBEC,$01 Frame #N$07 terminator.
N $CBED Sprite #N($67), Frame #N$08 ($10 bytes).
  $CBED,$02 X/ Y position offsets.
  $CBEF,$0E Pixel/ control data.
  $CBFD,$01 Frame #N$08 terminator.
  $CBFE,$01 Frame #N$09 terminator.
N $CBFF Sprite #N($67), Frame #N$0A ($09 bytes).
  $CBFF,$02 X/ Y position offsets.
  $CC01,$07 Pixel/ control data.
  $CC08,$01 Frame #N$0A terminator.
  $CC09,$01 Animation sequence terminator.
N $CC0A Sprite #N($68), Frame #N$01 (control byte).
  $CC0A,$01 Control data.
  $CC0B,$01 Frame #N$01 terminator.
N $CC0C Sprite #N($68), Frame #N$02 ($10 bytes).
  $CC0C,$02 X/ Y position offsets.
  $CC0E,$0E Pixel/ control data.
  $CC1C,$01 Frame #N$02 terminator.
  $CC1D,$01 Frame #N$03 terminator.
N $CC1E Sprite #N($68), Frame #N$04 ($19 bytes).
  $CC1E,$02 X/ Y position offsets.
  $CC20,$17 Pixel/ control data.
  $CC37,$01 Frame #N$04 terminator.
  $CC38,$01 Frame #N$05 terminator.
  $CC39,$01 Frame #N$06 terminator.
N $CC3A Sprite #N($68), Frame #N$07 ($10 bytes).
  $CC3A,$02 X/ Y position offsets.
  $CC3C,$0E Pixel/ control data.
  $CC4A,$01 Frame #N$07 terminator.
  $CC4B,$01 Frame #N$08 terminator.
  $CC4C,$01 Frame #N$09 terminator.
N $CC4D Sprite #N($68), Frame #N$0A ($10 bytes).
  $CC4D,$02 X/ Y position offsets.
  $CC4F,$0E Pixel/ control data.
  $CC5D,$01 Frame #N$0A terminator.
  $CC5E,$01 Animation sequence terminator.
N $CC5F Sprite #N($69), Frame #N$01 (control byte).
  $CC5F,$01 Control data.
  $CC60,$01 Frame #N$01 terminator.
N $CC61 Sprite #N($69), Frame #N$02 ($04 bytes).
  $CC61,$02 X/ Y position offsets.
  $CC63,$02 Pixel/ control data.
  $CC65,$01 Animation sequence terminator.
  $CC66,$01 Animation sequence terminator.
N $CC67 Sprite #N($6B), Frame #N$01.
  $CC67,$02 X/ Y position offsets.
  $CC69,$08 Pixel data (2 character rows × 4 bytes each).
  $CC71,$01 Frame #N$01 terminator.
  $CC72,$01 Frame #N$02 terminator.
N $CC73 Sprite #N($6B), Frame #N$03 ($19 bytes).
  $CC73,$02 X/ Y position offsets.
  $CC75,$17 Pixel/ control data.
  $CC8C,$01 Frame #N$03 terminator.
  $CC8D,$01 Frame #N$04 terminator.
  $CC8E,$01 Frame #N$05 terminator.
N $CC8F Sprite #N($6B), Frame #N$06 ($10 bytes).
  $CC8F,$02 X/ Y position offsets.
  $CC91,$0E Pixel/ control data.
  $CC9F,$01 Frame #N$06 terminator.
  $CCA0,$01 Frame #N$07 terminator.
  $CCA1,$01 Frame #N$08 terminator.
N $CCA2 Sprite #N($6B), Frame #N$09 ($08 bytes).
  $CCA2,$02 X/ Y position offsets.
  $CCA4,$06 Pixel/ control data.
  $CCAA,$01 Frame #N$09 terminator.
  $CCAB,$01 Animation sequence terminator.
N $CCAC Sprite #N($6C), Frame #N$01 (control byte).
  $CCAC,$01 Control data.
  $CCAD,$01 Frame #N$01 terminator.
N $CCAE Sprite #N($6C), Frame #N$02 (control byte).
  $CCAE,$01 Control data.
  $CCAF,$01 Animation sequence terminator.
  $CCB0,$01 Animation sequence terminator.
  $CCB1,$01 Animation sequence terminator.
N $CCB2 Sprite #N($6F), Frame #N$01 ($0C bytes).
  $CCB2,$02 X/ Y position offsets.
  $CCB4,$0A Pixel/ control data.
  $CCBE,$01 Frame #N$01 terminator.
  $CCBF,$01 Frame #N$02 terminator.
N $CCC0 Sprite #N($6F), Frame #N$03 ($19 bytes).
  $CCC0,$02 X/ Y position offsets.
  $CCC2,$17 Pixel/ control data.
  $CCD9,$01 Frame #N$03 terminator.
  $CCDA,$01 Frame #N$04 terminator.
N $CCDB Sprite #N($6F), Frame #N$05 ($11 bytes).
  $CCDB,$02 X/ Y position offsets.
  $CCDD,$0F Pixel/ control data.
  $CCEC,$01 Frame #N$05 terminator.
  $CCED,$01 Animation sequence terminator.
N $CCEE Sprite #N($70), Frame #N$01 ($06 bytes).
  $CCEE,$02 X/ Y position offsets.
  $CCF0,$04 Pixel/ control data.
  $CCF4,$01 Animation sequence terminator.
  $CCF5,$01 Animation sequence terminator.
N $CCF6 Sprite #N($72), Frame #N$01 ($12 bytes).
  $CCF6,$02 X/ Y position offsets.
  $CCF8,$10 Pixel/ control data.
  $CD08,$01 Frame #N$01 terminator.
  $CD09,$01 Frame #N$02 terminator.
N $CD0A Sprite #N($72), Frame #N$03 ($19 bytes).
  $CD0A,$02 X/ Y position offsets.
  $CD0C,$17 Pixel/ control data.
  $CD23,$01 Frame #N$03 terminator.
  $CD24,$01 Frame #N$04 terminator.
N $CD25 Sprite #N($72), Frame #N$05 ($11 bytes).
  $CD25,$02 X/ Y position offsets.
  $CD27,$0F Pixel/ control data.
  $CD36,$01 Frame #N$05 terminator.
  $CD37,$01 Animation sequence terminator.
N $CD38 Sprite #N($73), Frame #N$01 ($1A bytes).
  $CD38,$02 X/ Y position offsets.
  $CD3A,$18 Pixel/ control data.
  $CD52,$01 Frame #N$01 terminator.
  $CD53,$01 Frame #N$02 terminator.
N $CD54 Sprite #N($73), Frame #N$03 ($19 bytes).
  $CD54,$02 X/ Y position offsets.
  $CD56,$17 Pixel/ control data.
  $CD6D,$01 Frame #N$03 terminator.
  $CD6E,$01 Frame #N$04 terminator.
N $CD6F Sprite #N($73), Frame #N$05 ($11 bytes).
  $CD6F,$02 X/ Y position offsets.
  $CD71,$0F Pixel/ control data.
  $CD80,$01 Frame #N$05 terminator.
  $CD81,$01 Animation sequence terminator.
N $CD82 Sprite #N($74), Frame #N$01 ($1A bytes).
  $CD82,$02 X/ Y position offsets.
  $CD84,$18 Pixel/ control data.
  $CD9C,$01 Frame #N$01 terminator.
  $CD9D,$01 Frame #N$02 terminator.
N $CD9E Sprite #N($74), Frame #N$03 ($19 bytes).
  $CD9E,$02 X/ Y position offsets.
  $CDA0,$17 Pixel/ control data.
  $CDB7,$01 Frame #N$03 terminator.
  $CDB8,$01 Frame #N$04 terminator.
N $CDB9 Sprite #N($74), Frame #N$05 ($09 bytes).
  $CDB9,$02 X/ Y position offsets.
  $CDBB,$07 Pixel/ control data.
  $CDC2,$01 Frame #N$05 terminator.
  $CDC3,$01 Animation sequence terminator.
N $CDC4 Sprite #N($75), Frame #N$01 ($0D bytes).
  $CDC4,$02 X/ Y position offsets.
  $CDC6,$0B Pixel/ control data.
  $CDD1,$01 Animation sequence terminator.
  $CDD2,$01 Animation sequence terminator.
N $CDD3 Sprite #N($77), Frame #N$01 ($03 bytes).
  $CDD3,$02 X/ Y position offsets.
  $CDD5,$01 Pixel/ control data.
  $CDD6,$01 Frame #N$01 terminator.
  $CDD7,$01 Frame #N$02 terminator.
  $CDD8,$01 Frame #N$03 terminator.
N $CDD9 Sprite #N($77), Frame #N$04 ($18 bytes).
  $CDD9,$02 X/ Y position offsets.
  $CDDB,$16 Pixel/ control data.
  $CDF1,$01 Frame #N$04 terminator.
  $CDF2,$01 Frame #N$05 terminator.
N $CDF3 Sprite #N($77), Frame #N$06 ($19 bytes).
  $CDF3,$02 X/ Y position offsets.
  $CDF5,$17 Pixel/ control data.
  $CE0C,$01 Frame #N$06 terminator.
  $CE0D,$01 Animation sequence terminator.
N $CE0E Sprite #N($78), Frame #N$01 ($1A bytes).
  $CE0E,$02 X/ Y position offsets.
  $CE10,$18 Pixel/ control data.
  $CE28,$01 Frame #N$01 terminator.
N $CE29 Sprite #N($78), Frame #N$02 ($1A bytes).
  $CE29,$02 X/ Y position offsets.
  $CE2B,$18 Pixel/ control data.
  $CE43,$01 Frame #N$02 terminator.
N $CE44 Sprite #N($78), Frame #N$03 (control byte).
  $CE44,$01 Control data.
  $CE45,$01 Frame #N$03 terminator.
N $CE46 Sprite #N($78), Frame #N$04 ($03 bytes).
  $CE46,$02 X/ Y position offsets.
  $CE48,$01 Pixel/ control data.
  $CE49,$01 Animation sequence terminator.
N $CE4A Sprite #N($79), Frame #N$01 ($0C bytes).
  $CE4A,$02 X/ Y position offsets.
  $CE4C,$0A Pixel/ control data.
  $CE56,$01 Frame #N$01 terminator.
  $CE57,$01 Animation sequence terminator.
N $CE58 Sprite #N($7A), Frame #N$01 ($1A bytes).
  $CE58,$02 X/ Y position offsets.
  $CE5A,$18 Pixel/ control data.
  $CE72,$01 Frame #N$01 terminator.
N $CE73 Sprite #N($7A), Frame #N$02 ($17 bytes).
  $CE73,$02 X/ Y position offsets.
  $CE75,$15 Pixel/ control data.
  $CE8A,$01 Animation sequence terminator.
N $CE8B Sprite #N($7B), Frame #N$01 (position only).
  $CE8B,$02 X/ Y position offsets.
  $CE8D,$01 Frame #N$01 terminator.
N $CE8E Sprite #N($7B), Frame #N$02 (control byte).
  $CE8E,$01 Control data.
  $CE8F,$01 Frame #N$02 terminator.
N $CE90 Sprite #N($7B), Frame #N$03 ($03 bytes).
  $CE90,$02 X/ Y position offsets.
  $CE92,$01 Pixel/ control data.
  $CE93,$01 Animation sequence terminator.
N $CE94 Sprite #N($7C), Frame #N$01 ($0C bytes).
  $CE94,$02 X/ Y position offsets.
  $CE96,$0A Pixel/ control data.
  $CEA0,$01 Frame #N$01 terminator.
  $CEA1,$01 Animation sequence terminator.
N $CEA2 Sprite #N($7D), Frame #N$01 (control byte).
  $CEA2,$01 Control data.
  $CEA3,$01 Frame #N$01 terminator.
N $CEA4 Sprite #N($7D), Frame #N$02 ($10 bytes).
  $CEA4,$02 X/ Y position offsets.
  $CEA6,$0E Pixel/ control data.
  $CEB4,$01 Frame #N$02 terminator.
N $CEB5 Sprite #N($7D), Frame #N$03 ($1A bytes).
  $CEB5,$02 X/ Y position offsets.
  $CEB7,$18 Pixel/ control data.
  $CECF,$01 Frame #N$03 terminator.
N $CED0 Sprite #N($7D), Frame #N$04 ($07 bytes).
  $CED0,$02 X/ Y position offsets.
  $CED2,$05 Pixel/ control data.
  $CED7,$01 Animation sequence terminator.
N $CED8 Sprite #N($7E), Frame #N$01 ($12 bytes).
  $CED8,$02 X/ Y position offsets.
  $CEDA,$10 Pixel/ control data.
  $CEEA,$01 Frame #N$01 terminator.
N $CEEB Sprite #N($7E), Frame #N$02.
  $CEEB,$02 X/ Y position offsets.
  $CEED,$08 Pixel data (2 character rows × 4 bytes each).
  $CEF5,$01 Frame #N$02 terminator.
  $CEF6,$01 Animation sequence terminator.
N $CEF7 Sprite #N($7F), Frame #N$01 (control byte).
  $CEF7,$01 Control data.
  $CEF8,$01 Frame #N$01 terminator.
N $CEF9 Sprite #N($7F), Frame #N$02 ($10 bytes).
  $CEF9,$02 X/ Y position offsets.
  $CEFB,$0E Pixel/ control data.
  $CF09,$01 Frame #N$02 terminator.
N $CF0A Sprite #N($7F), Frame #N$03 (control byte).
  $CF0A,$01 Control data.
  $CF0B,$01 Frame #N$03 terminator.
N $CF0C Sprite #N($7F), Frame #N$04 ($10 bytes).
  $CF0C,$02 X/ Y position offsets.
  $CF0E,$0E Pixel/ control data.
  $CF1C,$01 Frame #N$04 terminator.
N $CF1D Sprite #N($7F), Frame #N$05 (control byte).
  $CF1D,$01 Control data.
  $CF1E,$01 Frame #N$05 terminator.
N $CF1F Sprite #N($7F), Frame #N$06 ($0D bytes).
  $CF1F,$02 X/ Y position offsets.
  $CF21,$0B Pixel/ control data.
  $CF2C,$01 Animation sequence terminator.
N $CF2D Sprite #N($80), Frame #N$01 (position only).
  $CF2D,$02 X/ Y position offsets.
  $CF2F,$01 Frame #N$01 terminator.
N $CF30 Sprite #N($80), Frame #N$02.
  $CF30,$02 X/ Y position offsets.
  $CF32,$08 Pixel data (2 character rows × 4 bytes each).
  $CF3A,$01 Frame #N$02 terminator.
  $CF3B,$01 Animation sequence terminator.
N $CF3C Sprite #N($81), Frame #N$01 ($12 bytes).
  $CF3C,$02 X/ Y position offsets.
  $CF3E,$10 Pixel/ control data.
  $CF4E,$01 Frame #N$01 terminator.
N $CF4F Sprite #N($81), Frame #N$02 ($1A bytes).
  $CF4F,$02 X/ Y position offsets.
  $CF51,$18 Pixel/ control data.
  $CF69,$01 Frame #N$02 terminator.
N $CF6A Sprite #N($81), Frame #N$03 ($07 bytes).
  $CF6A,$02 X/ Y position offsets.
  $CF6C,$05 Pixel/ control data.
  $CF71,$01 Animation sequence terminator.
  $CF72,$01 Animation sequence terminator.
N $CF73 Sprite #N($83), Frame #N$01 ($11 bytes).
  $CF73,$02 X/ Y position offsets.
  $CF75,$0F Pixel/ control data.
  $CF84,$01 Frame #N$01 terminator.
  $CF85,$01 Animation sequence terminator.
N $CF86 Sprite #N($84), Frame #N$01 ($12 bytes).
  $CF86,$02 X/ Y position offsets.
  $CF88,$10 Pixel/ control data.
  $CF98,$01 Frame #N$01 terminator.
N $CF99 Sprite #N($84), Frame #N$02 ($1A bytes).
  $CF99,$02 X/ Y position offsets.
  $CF9B,$18 Pixel/ control data.
  $CFB3,$01 Frame #N$02 terminator.
N $CFB4 Sprite #N($84), Frame #N$03 ($0C bytes).
  $CFB4,$02 X/ Y position offsets.
  $CFB6,$0A Pixel/ control data.
  $CFC0,$01 Animation sequence terminator.
N $CFC1 Sprite #N($85), Frame #N$01 ($0D bytes).
  $CFC1,$02 X/ Y position offsets.
  $CFC3,$0B Pixel/ control data.
  $CFCE,$01 Frame #N$01 terminator.
  $CFCF,$01 Animation sequence terminator.
N $CFD0 Sprite #N($86), Frame #N$01 ($12 bytes).
  $CFD0,$02 X/ Y position offsets.
  $CFD2,$10 Pixel/ control data.
  $CFE2,$01 Frame #N$01 terminator.
N $CFE3 Sprite #N($86), Frame #N$02 (control byte).
  $CFE3,$01 Control data.
  $CFE4,$01 Frame #N$02 terminator.
N $CFE5 Sprite #N($86), Frame #N$03 ($18 bytes).
  $CFE5,$02 X/ Y position offsets.
  $CFE7,$16 Pixel/ control data.
  $CFFD,$01 Frame #N$03 terminator.
N $CFFE Sprite #N($86), Frame #N$04 ($1A bytes).
  $CFFE,$02 X/ Y position offsets.
  $D000,$18 Pixel/ control data.
  $D018,$01 Frame #N$04 terminator.
  $D019,$01 Animation sequence terminator.
N $D01A Sprite #N($87), Frame #N$01 ($1A bytes).
  $D01A,$02 X/ Y position offsets.
  $D01C,$18 Pixel/ control data.
  $D034,$01 Frame #N$01 terminator.
N $D035 Sprite #N($87), Frame #N$02 ($1A bytes).
  $D035,$02 X/ Y position offsets.
  $D037,$18 Pixel/ control data.
  $D04F,$01 Frame #N$02 terminator.
N $D050 Sprite #N($87), Frame #N$03 ($12 bytes).
  $D050,$02 X/ Y position offsets.
  $D052,$10 Pixel/ control data.
  $D062,$01 Frame #N$03 terminator.
N $D063 Sprite #N($87), Frame #N$04 (control byte).
  $D063,$01 Control data.
  $D064,$01 Frame #N$04 terminator.
N $D065 Sprite #N($87), Frame #N$05 ($10 bytes).
  $D065,$02 X/ Y position offsets.
  $D067,$0E Pixel/ control data.
  $D075,$01 Frame #N$05 terminator.
  $D076,$01 Animation sequence terminator.
N $D077 Sprite #N($88), Frame #N$01 ($05 bytes).
  $D077,$02 X/ Y position offsets.
  $D079,$03 Pixel/ control data.
  $D07C,$01 Animation sequence terminator.
N $D07D Sprite #N($89), Frame #N$01 ($04 bytes).
  $D07D,$02 X/ Y position offsets.
  $D07F,$02 Pixel/ control data.
  $D081,$01 Frame #N$01 terminator.
N $D082 Sprite #N($89), Frame #N$02 (control byte).
  $D082,$01 Control data.
  $D083,$01 Frame #N$02 terminator.
N $D084 Sprite #N($89), Frame #N$03 ($10 bytes).
  $D084,$02 X/ Y position offsets.
  $D086,$0E Pixel/ control data.
  $D094,$01 Frame #N$03 terminator.
N $D095 Sprite #N($89), Frame #N$04 (control byte).
  $D095,$01 Control data.
  $D096,$01 Frame #N$04 terminator.
N $D097 Sprite #N($89), Frame #N$05 ($06 bytes).
  $D097,$02 X/ Y position offsets.
  $D099,$04 Pixel/ control data.
  $D09D,$01 Animation sequence terminator.
  $D09E,$01 Animation sequence terminator.
N $D09F Sprite #N($8B), Frame #N$01 ($08 bytes).
  $D09F,$02 X/ Y position offsets.
  $D0A1,$06 Pixel/ control data.
  $D0A7,$01 Frame #N$01 terminator.
N $D0A8 Sprite #N($8B), Frame #N$02 (control byte).
  $D0A8,$01 Control data.
  $D0A9,$01 Frame #N$02 terminator.
N $D0AA Sprite #N($8B), Frame #N$03 ($10 bytes).
  $D0AA,$02 X/ Y position offsets.
  $D0AC,$0E Pixel/ control data.
  $D0BA,$01 Frame #N$03 terminator.
N $D0BB Sprite #N($8B), Frame #N$04 (control byte).
  $D0BB,$01 Control data.
  $D0BC,$01 Frame #N$04 terminator.
N $D0BD Sprite #N($8B), Frame #N$05 ($0E bytes).
  $D0BD,$02 X/ Y position offsets.
  $D0BF,$0C Pixel/ control data.
  $D0CB,$01 Animation sequence terminator.
N $D0CC Sprite #N($8C), Frame #N$01 (control byte).
  $D0CC,$01 Control data.
  $D0CD,$01 Frame #N$01 terminator.
  $D0CE,$01 Animation sequence terminator.
N $D0CF Sprite #N($8D), Frame #N$01 ($12 bytes).
  $D0CF,$02 X/ Y position offsets.
  $D0D1,$10 Pixel/ control data.
  $D0E1,$01 Frame #N$01 terminator.
N $D0E2 Sprite #N($8D), Frame #N$02 (control byte).
  $D0E2,$01 Control data.
  $D0E3,$01 Frame #N$02 terminator.
N $D0E4 Sprite #N($8D), Frame #N$03 ($0F bytes).
  $D0E4,$02 X/ Y position offsets.
  $D0E6,$0D Pixel/ control data.
  $D0F3,$01 Animation sequence terminator.
N $D0F4 Sprite #N($8E), Frame #N$01 ($08 bytes).
  $D0F4,$02 X/ Y position offsets.
  $D0F6,$06 Pixel/ control data.
  $D0FC,$01 Frame #N$01 terminator.
N $D0FD Sprite #N($8E), Frame #N$02 (control byte).
  $D0FD,$01 Control data.
  $D0FE,$01 Frame #N$02 terminator.
N $D0FF Sprite #N($8E), Frame #N$03 ($0F bytes).
  $D0FF,$02 X/ Y position offsets.
  $D101,$0D Pixel/ control data.
  $D10E,$01 Animation sequence terminator.
  $D10F,$01 Frame #N$01 terminator.
  $D110,$01 Animation sequence terminator.
N $D111 Sprite #N($90), Frame #N$01 ($12 bytes).
  $D111,$02 X/ Y position offsets.
  $D113,$10 Pixel/ control data.
  $D123,$01 Frame #N$01 terminator.
N $D124 Sprite #N($90), Frame #N$02 (control byte).
  $D124,$01 Control data.
  $D125,$01 Frame #N$02 terminator.
N $D126 Sprite #N($90), Frame #N$03 ($0F bytes).
  $D126,$02 X/ Y position offsets.
  $D128,$0D Pixel/ control data.
  $D135,$01 Animation sequence terminator.
N $D136 Sprite #N($91), Frame #N$01 ($08 bytes).
  $D136,$02 X/ Y position offsets.
  $D138,$06 Pixel/ control data.
  $D13E,$01 Frame #N$01 terminator.
N $D13F Sprite #N($91), Frame #N$02 ($19 bytes).
  $D13F,$02 X/ Y position offsets.
  $D141,$17 Pixel/ control data.
  $D158,$01 Animation sequence terminator.
  $D159,$01 Frame #N$01 terminator.
N $D15A Sprite #N($92), Frame #N$02 ($12 bytes).
  $D15A,$02 X/ Y position offsets.
  $D15C,$10 Pixel/ control data.
  $D16C,$01 Frame #N$02 terminator.
  $D16D,$01 Animation sequence terminator.
N $D16E Sprite #N($93), Frame #N$01 (control byte).
  $D16E,$01 Control data.
  $D16F,$01 Frame #N$01 terminator.
N $D170 Sprite #N($93), Frame #N$02 ($08 bytes).
  $D170,$02 X/ Y position offsets.
  $D172,$06 Pixel/ control data.
  $D178,$01 Frame #N$02 terminator.
N $D179 Sprite #N($93), Frame #N$03 ($12 bytes).
  $D179,$02 X/ Y position offsets.
  $D17B,$10 Pixel/ control data.
  $D18B,$01 Frame #N$03 terminator.
N $D18C Sprite #N($93), Frame #N$04 (control byte).
  $D18C,$01 Control data.
  $D18D,$01 Frame #N$04 terminator.
N $D18E Sprite #N($93), Frame #N$05 ($10 bytes).
  $D18E,$02 X/ Y position offsets.
  $D190,$0E Pixel/ control data.
  $D19E,$01 Frame #N$05 terminator.
N $D19F Sprite #N($93), Frame #N$06 (control byte).
  $D19F,$01 Control data.
  $D1A0,$01 Frame #N$06 terminator.
N $D1A1 Sprite #N($93), Frame #N$07 ($05 bytes).
  $D1A1,$02 X/ Y position offsets.
  $D1A3,$03 Pixel/ control data.
  $D1A6,$01 Animation sequence terminator.
  $D1A7,$01 Animation sequence terminator.
N $D1A8 Sprite #N($95), Frame #N$01 ($03 bytes).
  $D1A8,$02 X/ Y position offsets.
  $D1AA,$01 Pixel/ control data.
  $D1AB,$01 Animation sequence terminator.
N $D1AC Sprite #N($96), Frame #N$01 ($04 bytes).
  $D1AC,$02 X/ Y position offsets.
  $D1AE,$02 Pixel/ control data.
  $D1B0,$01 Animation sequence terminator.
  $D1B1,$01 Frame #N$01 terminator.
N $D1B2 Sprite #N($97), Frame #N$02.
  $D1B2,$02 X/ Y position offsets.
  $D1B4,$08 Pixel data (2 character rows × 4 bytes each).
  $D1BC,$01 Frame #N$02 terminator.
N $D1BD Sprite #N($97), Frame #N$03.
  $D1BD,$02 X/ Y position offsets.
  $D1BF,$08 Pixel data (2 character rows × 4 bytes each).
  $D1C7,$01 Frame #N$03 terminator.
N $D1C8 Sprite #N($97), Frame #N$04 ($12 bytes).
  $D1C8,$02 X/ Y position offsets.
  $D1CA,$10 Pixel/ control data.
  $D1DA,$01 Frame #N$04 terminator.
  $D1DB,$01 Animation sequence terminator.
N $D1DC Sprite #N($98), Frame #N$01.
  $D1DC,$02 X/ Y position offsets.
  $D1DE,$08 Pixel data (2 character rows × 4 bytes each).
  $D1E6,$01 Frame #N$01 terminator.
N $D1E7 Sprite #N($98), Frame #N$02 ($09 bytes).
  $D1E7,$02 X/ Y position offsets.
  $D1E9,$07 Pixel/ control data.
  $D1F0,$01 Animation sequence terminator.
  $D1F1,$01 Frame #N$01 terminator.
N $D1F2 Sprite #N($99), Frame #N$02 (control byte).
  $D1F2,$01 Control data.
  $D1F3,$01 Frame #N$02 terminator.
N $D1F4 Sprite #N($99), Frame #N$03 ($10 bytes).
  $D1F4,$02 X/ Y position offsets.
  $D1F6,$0E Pixel/ control data.
  $D204,$01 Frame #N$03 terminator.
N $D205 Sprite #N($99), Frame #N$04 ($09 bytes).
  $D205,$02 X/ Y position offsets.
  $D207,$07 Pixel/ control data.
  $D20E,$01 Animation sequence terminator.
  $D20F,$01 Frame #N$01 terminator.
N $D210 Sprite #N($9A), Frame #N$02.
  $D210,$02 X/ Y position offsets.
  $D212,$08 Pixel data (2 character rows × 4 bytes each).
  $D21A,$01 Frame #N$02 terminator.
N $D21B Sprite #N($9A), Frame #N$03 ($12 bytes).
  $D21B,$02 X/ Y position offsets.
  $D21D,$10 Pixel/ control data.
  $D22D,$01 Frame #N$03 terminator.
N $D22E Sprite #N($9A), Frame #N$04 (control byte).
  $D22E,$01 Control data.
  $D22F,$01 Frame #N$04 terminator.
N $D230 Sprite #N($9A), Frame #N$05 ($05 bytes).
  $D230,$02 X/ Y position offsets.
  $D232,$03 Pixel/ control data.
  $D235,$01 Animation sequence terminator.
  $D236,$01 Animation sequence terminator.
N $D237 Sprite #N($9C), Frame #N$01 ($08 bytes).
  $D237,$02 X/ Y position offsets.
  $D239,$06 Pixel/ control data.
  $D23F,$01 Animation sequence terminator.
  $D240,$01 Frame #N$01 terminator.
  $D241,$01 Animation sequence terminator.
N $D242 Sprite #N($9E), Frame #N$01 (control byte).
  $D242,$01 Control data.
  $D243,$01 Frame #N$01 terminator.
N $D244 Sprite #N($9E), Frame #N$02 ($08 bytes).
  $D244,$02 X/ Y position offsets.
  $D246,$06 Pixel/ control data.
  $D24C,$01 Frame #N$02 terminator.
N $D24D Sprite #N($9E), Frame #N$03 ($12 bytes).
  $D24D,$02 X/ Y position offsets.
  $D24F,$10 Pixel/ control data.
  $D25F,$01 Frame #N$03 terminator.
N $D260 Sprite #N($9E), Frame #N$04 (control byte).
  $D260,$01 Control data.
  $D261,$01 Frame #N$04 terminator.
N $D262 Sprite #N($9E), Frame #N$05 ($10 bytes).
  $D262,$02 X/ Y position offsets.
  $D264,$0E Pixel/ control data.
  $D272,$01 Frame #N$05 terminator.
N $D273 Sprite #N($9E), Frame #N$06 (control byte).
  $D273,$01 Control data.
  $D274,$01 Frame #N$06 terminator.
N $D275 Sprite #N($9E), Frame #N$07 ($05 bytes).
  $D275,$02 X/ Y position offsets.
  $D277,$03 Pixel/ control data.
  $D27A,$01 Animation sequence terminator.
  $D27B,$01 Animation sequence terminator.
N $D27C Sprite #N($A0), Frame #N$01 ($03 bytes).
  $D27C,$02 X/ Y position offsets.
  $D27E,$01 Pixel/ control data.
  $D27F,$01 Animation sequence terminator.
N $D280 Sprite #N($A1), Frame #N$01 ($04 bytes).
  $D280,$02 X/ Y position offsets.
  $D282,$02 Pixel/ control data.
  $D284,$01 Animation sequence terminator.
  $D285,$01 Frame #N$01 terminator.
N $D286 Sprite #N($A2), Frame #N$02.
  $D286,$02 X/ Y position offsets.
  $D288,$08 Pixel data (2 character rows × 4 bytes each).
  $D290,$01 Frame #N$02 terminator.
N $D291 Sprite #N($A2), Frame #N$03 ($1A bytes).
  $D291,$02 X/ Y position offsets.
  $D293,$18 Pixel/ control data.
  $D2AB,$01 Frame #N$03 terminator.
N $D2AC Sprite #N($A2), Frame #N$04 ($08 bytes).
  $D2AC,$02 X/ Y position offsets.
  $D2AE,$06 Pixel/ control data.
  $D2B4,$01 Animation sequence terminator.
  $D2B5,$01 Animation sequence terminator.
  $D2B6,$01 Animation sequence terminator.
  $D2B7,$01 Animation sequence terminator.
  $D2B8,$01 Animation sequence terminator.
  $D2B9,$01 Animation sequence terminator.
  $D2BA,$01 Animation sequence terminator.
N $D2BB Sprite #N($A9), Frame #N$01 ($0B bytes).
  $D2BB,$02 X/ Y position offsets.
  $D2BD,$09 Pixel/ control data.
  $D2C6,$01 Frame #N$01 terminator.
  $D2C7,$01 Animation sequence terminator.
N $D2C8 Sprite #N($AA), Frame #N$01.
  $D2C8,$02 X/ Y position offsets.
  $D2CA,$08 Pixel data (2 character rows × 4 bytes each).
  $D2D2,$01 Frame #N$01 terminator.
N $D2D3 Sprite #N($AA), Frame #N$02 ($09 bytes).
  $D2D3,$02 X/ Y position offsets.
  $D2D5,$07 Pixel/ control data.
  $D2DC,$01 Animation sequence terminator.
  $D2DD,$01 Frame #N$01 terminator.
N $D2DE Sprite #N($AB), Frame #N$02 (control byte).
  $D2DE,$01 Control data.
  $D2DF,$01 Frame #N$02 terminator.
N $D2E0 Sprite #N($AB), Frame #N$03 ($10 bytes).
  $D2E0,$02 X/ Y position offsets.
  $D2E2,$0E Pixel/ control data.
  $D2F0,$01 Frame #N$03 terminator.
N $D2F1 Sprite #N($AB), Frame #N$04 ($09 bytes).
  $D2F1,$02 X/ Y position offsets.
  $D2F3,$07 Pixel/ control data.
  $D2FA,$01 Animation sequence terminator.
  $D2FB,$01 Frame #N$01 terminator.
N $D2FC Sprite #N($AC), Frame #N$02.
  $D2FC,$02 X/ Y position offsets.
  $D2FE,$08 Pixel data (2 character rows × 4 bytes each).
  $D306,$01 Frame #N$02 terminator.
N $D307 Sprite #N($AC), Frame #N$03 ($1A bytes).
  $D307,$02 X/ Y position offsets.
  $D309,$18 Pixel/ control data.
  $D321,$01 Frame #N$03 terminator.
  $D322,$01 Animation sequence terminator.
N $D323 Sprite #N($AD), Frame #N$01.
  $D323,$02 X/ Y position offsets.
  $D325,$08 Pixel data (2 character rows × 4 bytes each).
  $D32D,$01 Frame #N$01 terminator.
N $D32E Sprite #N($AD), Frame #N$02 ($09 bytes).
  $D32E,$02 X/ Y position offsets.
  $D330,$07 Pixel/ control data.
  $D337,$01 Animation sequence terminator.
  $D338,$01 Frame #N$01 terminator.
N $D339 Sprite #N($AE), Frame #N$02 (control byte).
  $D339,$01 Control data.
  $D33A,$01 Frame #N$02 terminator.
N $D33B Sprite #N($AE), Frame #N$03 ($10 bytes).
  $D33B,$02 X/ Y position offsets.
  $D33D,$0E Pixel/ control data.
  $D34B,$01 Frame #N$03 terminator.
N $D34C Sprite #N($AE), Frame #N$04 ($09 bytes).
  $D34C,$02 X/ Y position offsets.
  $D34E,$07 Pixel/ control data.
  $D355,$01 Animation sequence terminator.
  $D356,$01 Frame #N$01 terminator.
N $D357 Sprite #N($AF), Frame #N$02 (control byte).
  $D357,$01 Control data.
  $D358,$01 Frame #N$02 terminator.
N $D359 Sprite #N($AF), Frame #N$03 ($10 bytes).
  $D359,$02 X/ Y position offsets.
  $D35B,$0E Pixel/ control data.
  $D369,$01 Frame #N$03 terminator.
N $D36A Sprite #N($AF), Frame #N$04 ($1A bytes).
  $D36A,$02 X/ Y position offsets.
  $D36C,$18 Pixel/ control data.
  $D384,$01 Frame #N$04 terminator.
  $D385,$01 Animation sequence terminator.
N $D386 Sprite #N($B0), Frame #N$01.
  $D386,$02 X/ Y position offsets.
  $D388,$08 Pixel data (2 character rows × 4 bytes each).
  $D390,$01 Frame #N$01 terminator.
N $D391 Sprite #N($B0), Frame #N$02 ($09 bytes).
  $D391,$02 X/ Y position offsets.
  $D393,$07 Pixel/ control data.
  $D39A,$01 Animation sequence terminator.
  $D39B,$01 Frame #N$01 terminator.
N $D39C Sprite #N($B1), Frame #N$02 (control byte).
  $D39C,$01 Control data.
  $D39D,$01 Frame #N$02 terminator.
N $D39E Sprite #N($B1), Frame #N$03 ($10 bytes).
  $D39E,$02 X/ Y position offsets.
  $D3A0,$0E Pixel/ control data.
  $D3AE,$01 Frame #N$03 terminator.
N $D3AF Sprite #N($B1), Frame #N$04 ($09 bytes).
  $D3AF,$02 X/ Y position offsets.
  $D3B1,$07 Pixel/ control data.
  $D3B8,$01 Animation sequence terminator.
  $D3B9,$01 Frame #N$01 terminator.
N $D3BA Sprite #N($B2), Frame #N$02.
  $D3BA,$02 X/ Y position offsets.
  $D3BC,$08 Pixel data (2 character rows × 4 bytes each).
  $D3C4,$01 Frame #N$02 terminator.
N $D3C5 Sprite #N($B2), Frame #N$03.
  $D3C5,$02 X/ Y position offsets.
  $D3C7,$08 Pixel data (2 character rows × 4 bytes each).
  $D3CF,$01 Frame #N$03 terminator.
N $D3D0 Sprite #N($B2), Frame #N$04 (position only).
  $D3D0,$02 X/ Y position offsets.
  $D3D2,$01 Animation sequence terminator.
N $D3D3 Sprite #N($B3), Frame #N$01 ($07 bytes).
  $D3D3,$02 X/ Y position offsets.
  $D3D5,$05 Pixel/ control data.
  $D3DA,$01 Frame #N$01 terminator.
  $D3DB,$01 Animation sequence terminator.
N $D3DC Sprite #N($B4), Frame #N$01 ($12 bytes).
  $D3DC,$02 X/ Y position offsets.
  $D3DE,$10 Pixel/ control data.
  $D3EE,$01 Frame #N$01 terminator.
N $D3EF Sprite #N($B4), Frame #N$02 (control byte).
  $D3EF,$01 Control data.
  $D3F0,$01 Frame #N$02 terminator.
N $D3F1 Sprite #N($B4), Frame #N$03 ($18 bytes).
  $D3F1,$02 X/ Y position offsets.
  $D3F3,$16 Pixel/ control data.
  $D409,$01 Frame #N$03 terminator.
N $D40A Sprite #N($B4), Frame #N$04 ($1A bytes).
  $D40A,$02 X/ Y position offsets.
  $D40C,$18 Pixel/ control data.
  $D424,$01 Frame #N$04 terminator.
  $D425,$01 Animation sequence terminator.
N $D426 Sprite #N($B5), Frame #N$01.
  $D426,$02 X/ Y position offsets.
  $D428,$08 Pixel data (2 character rows × 4 bytes each).
  $D430,$01 Frame #N$01 terminator.
N $D431 Sprite #N($B5), Frame #N$02 ($1A bytes).
  $D431,$02 X/ Y position offsets.
  $D433,$18 Pixel/ control data.
  $D44B,$01 Frame #N$02 terminator.
N $D44C Sprite #N($B5), Frame #N$03 ($1A bytes).
  $D44C,$02 X/ Y position offsets.
  $D44E,$18 Pixel/ control data.
  $D466,$01 Frame #N$03 terminator.
N $D467 Sprite #N($B5), Frame #N$04 (control byte).
  $D467,$01 Control data.
  $D468,$01 Frame #N$04 terminator.
N $D469 Sprite #N($B5), Frame #N$05 (position only).
  $D469,$02 X/ Y position offsets.
  $D46B,$01 Animation sequence terminator.
  $D46C,$01 Animation sequence terminator.
  $D46D,$01 Animation sequence terminator.
N $D46E Sprite #N($B8), Frame #N$01 ($0B bytes).
  $D46E,$02 X/ Y position offsets.
  $D470,$09 Pixel/ control data.
  $D479,$01 Frame #N$01 terminator.
  $D47A,$01 Animation sequence terminator.
N $D47B Sprite #N($B9), Frame #N$01 (control byte).
  $D47B,$01 Control data.
  $D47C,$01 Frame #N$01 terminator.
N $D47D Sprite #N($B9), Frame #N$02 ($06 bytes).
  $D47D,$02 X/ Y position offsets.
  $D47F,$04 Pixel/ control data.
  $D483,$01 Animation sequence terminator.
N $D484 Sprite #N($BA), Frame #N$01 ($09 bytes).
  $D484,$02 X/ Y position offsets.
  $D486,$07 Pixel/ control data.
  $D48D,$01 Frame #N$01 terminator.
N $D48E Sprite #N($BA), Frame #N$02 ($0B bytes).
  $D48E,$02 X/ Y position offsets.
  $D490,$09 Pixel/ control data.
  $D499,$01 Animation sequence terminator.
  $D49A,$01 Animation sequence terminator.
N $D49B Sprite #N($BC), Frame #N$01 ($0D bytes).
  $D49B,$02 X/ Y position offsets.
  $D49D,$0B Pixel/ control data.
  $D4A8,$01 Frame #N$01 terminator.
N $D4A9 Sprite #N($BC), Frame #N$02 ($06 bytes).
  $D4A9,$02 X/ Y position offsets.
  $D4AB,$04 Pixel/ control data.
  $D4AF,$01 Animation sequence terminator.
  $D4B0,$01 Animation sequence terminator.
  $D4B1,$01 Animation sequence terminator.
N $D4B2 Sprite #N($BF), Frame #N$01 (position only).
  $D4B2,$02 X/ Y position offsets.
  $D4B4,$01 Animation sequence terminator.
  $D4B5,$01 Animation sequence terminator.
N $D4B6 Sprite #N($C1), Frame #N$01 ($0D bytes).
  $D4B6,$02 X/ Y position offsets.
  $D4B8,$0B Pixel/ control data.
  $D4C3,$01 Frame #N$01 terminator.
  $D4C4,$01 Animation sequence terminator.
N $D4C5 Sprite #N($C2), Frame #N$01.
  $D4C5,$02 X/ Y position offsets.
  $D4C7,$08 Pixel data (2 character rows × 4 bytes each).
  $D4CF,$01 Frame #N$01 terminator.
N $D4D0 Sprite #N($C2), Frame #N$02 ($09 bytes).
  $D4D0,$02 X/ Y position offsets.
  $D4D2,$07 Pixel/ control data.
  $D4D9,$01 Animation sequence terminator.
  $D4DA,$01 Frame #N$01 terminator.
N $D4DB Sprite #N($C3), Frame #N$02 (control byte).
  $D4DB,$01 Control data.
  $D4DC,$01 Frame #N$02 terminator.
N $D4DD Sprite #N($C3), Frame #N$03 ($10 bytes).
  $D4DD,$02 X/ Y position offsets.
  $D4DF,$0E Pixel/ control data.
  $D4ED,$01 Frame #N$03 terminator.
N $D4EE Sprite #N($C3), Frame #N$04 ($11 bytes).
  $D4EE,$02 X/ Y position offsets.
  $D4F0,$0F Pixel/ control data.
  $D4FF,$01 Animation sequence terminator.
N $D500 Sprite #N($C4), Frame #N$01 ($07 bytes).
  $D500,$02 X/ Y position offsets.
  $D502,$05 Pixel/ control data.
  $D507,$01 Animation sequence terminator.
  $D508,$01 Frame #N$01 terminator.
N $D509 Sprite #N($C5), Frame #N$02 ($1A bytes).
  $D509,$02 X/ Y position offsets.
  $D50B,$18 Pixel/ control data.
  $D523,$01 Frame #N$02 terminator.
  $D524,$01 Animation sequence terminator.
N $D525 Sprite #N($C6), Frame #N$01.
  $D525,$02 X/ Y position offsets.
  $D527,$08 Pixel data (2 character rows × 4 bytes each).
  $D52F,$01 Frame #N$01 terminator.
N $D530 Sprite #N($C6), Frame #N$02 ($09 bytes).
  $D530,$02 X/ Y position offsets.
  $D532,$07 Pixel/ control data.
  $D539,$01 Animation sequence terminator.
  $D53A,$01 Frame #N$01 terminator.
N $D53B Sprite #N($C7), Frame #N$02 ($1A bytes).
  $D53B,$02 X/ Y position offsets.
  $D53D,$18 Pixel/ control data.
  $D555,$01 Frame #N$02 terminator.
N $D556 Sprite #N($C7), Frame #N$03 ($19 bytes).
  $D556,$02 X/ Y position offsets.
  $D558,$17 Pixel/ control data.
  $D56F,$01 Animation sequence terminator.
  $D570,$01 Frame #N$01 terminator.
N $D571 Sprite #N($C8), Frame #N$02 (control byte).
  $D571,$01 Control data.
  $D572,$01 Frame #N$02 terminator.
N $D573 Sprite #N($C8), Frame #N$03 (control byte).
  $D573,$01 Control data.
  $D574,$01 Animation sequence terminator.
  $D575,$01 Animation sequence terminator.
N $D576 Sprite #N($CA), Frame #N$01 ($08 bytes).
  $D576,$02 X/ Y position offsets.
  $D578,$06 Pixel/ control data.
  $D57E,$01 Animation sequence terminator.
N $D57F Sprite #N($CB), Frame #N$01 ($04 bytes).
  $D57F,$02 X/ Y position offsets.
  $D581,$02 Pixel/ control data.
  $D583,$01 Frame #N$01 terminator.
  $D584,$01 Animation sequence terminator.
N $D585 Sprite #N($CC), Frame #N$01.
  $D585,$02 X/ Y position offsets.
  $D587,$08 Pixel data (2 character rows × 4 bytes each).
  $D58F,$01 Frame #N$01 terminator.
N $D590 Sprite #N($CC), Frame #N$02 ($09 bytes).
  $D590,$02 X/ Y position offsets.
  $D592,$07 Pixel/ control data.
  $D599,$01 Animation sequence terminator.
  $D59A,$01 Frame #N$01 terminator.
N $D59B Sprite #N($CD), Frame #N$02 ($1A bytes).
  $D59B,$1A #UDGARRAY$01,attr=$07,scale=$04,step=$01($D59B-$D5B3-$08)(kangaroo)
  $D5B5,$01 Frame #N$02 terminator.
N $D5B6 Sprite #N($CD), Frame #N$03 (control byte).
  $D5B6,$01 Control data.
  $D5B7,$01 Frame #N$03 terminator.
N $D5B8 Sprite #N($CD), Frame #N$04 ($0F bytes).
  $D5B8,$02 X/ Y position offsets.
  $D5BA,$0D Pixel/ control data.
  $D5C7,$01 Animation sequence terminator.
  $D5C8,$01 Frame #N$01 terminator.
  $D5C9,$01 Animation sequence terminator.
N $D5CA Sprite #N($CF), Frame #N$01 (control byte).
  $D5CA,$01 Control data.
  $D5CB,$01 Frame #N$01 terminator.
N $D5CC Sprite #N($CF), Frame #N$02 ($10 bytes).
  $D5CC,$02 X/ Y position offsets.
  $D5CE,$0E Pixel/ control data.
  $D5DC,$01 Frame #N$02 terminator.
N $D5DD Sprite #N($CF), Frame #N$03 ($1A bytes).
  $D5DD,$02 X/ Y position offsets.
  $D5DF,$18 Pixel/ control data.
  $D5F7,$01 Frame #N$03 terminator.
N $D5F8 Sprite #N($CF), Frame #N$04 (control byte).
  $D5F8,$01 Control data.
  $D5F9,$01 Frame #N$04 terminator.
  $D5FA,$01 Animation sequence terminator.
  $D5FB,$01 Animation sequence terminator.
  $D5FC,$01 Animation sequence terminator.
N $D5FD Sprite #N($D2), Frame #N$01 ($0D bytes).
  $D5FD,$02 X/ Y position offsets.
  $D5FF,$0B Pixel/ control data.
  $D60A,$01 Frame #N$01 terminator.
N $D60B Sprite #N($D2), Frame #N$02 (position only).
  $D60B,$02 X/ Y position offsets.
  $D60D,$01 Animation sequence terminator.
  $D60E,$01 Animation sequence terminator.
  $D60F,$01 Animation sequence terminator.
N $D610 Sprite #N($D5), Frame #N$01 ($03 bytes).
  $D610,$02 X/ Y position offsets.
  $D612,$01 Pixel/ control data.
  $D613,$01 Animation sequence terminator.
N $D614 Sprite #N($D6), Frame #N$01 (control byte).
  $D614,$01 Control data.
  $D615,$01 Frame #N$01 terminator.
  $D616,$01 Animation sequence terminator.
N $D617 Sprite #N($D7), Frame #N$01 (control byte).
  $D617,$01 Control data.
  $D618,$01 Frame #N$01 terminator.
N $D619 Sprite #N($D7), Frame #N$02 ($10 bytes).
  $D619,$02 X/ Y position offsets.
  $D61B,$0E Pixel/ control data.
  $D629,$01 Frame #N$02 terminator.
N $D62A Sprite #N($D7), Frame #N$03 (control byte).
  $D62A,$01 Control data.
  $D62B,$01 Frame #N$03 terminator.
N $D62C Sprite #N($D7), Frame #N$04 ($10 bytes).
  $D62C,$02 X/ Y position offsets.
  $D62E,$0E Pixel/ control data.
  $D63C,$01 Frame #N$04 terminator.
  $D63D,$01 Animation sequence terminator.
N $D63E Sprite #N($D8), Frame #N$01 (control byte).
  $D63E,$01 Control data.
  $D63F,$01 Frame #N$01 terminator.
N $D640 Sprite #N($D8), Frame #N$02 ($10 bytes).
  $D640,$02 X/ Y position offsets.
  $D642,$0E Pixel/ control data.
  $D650,$01 Frame #N$02 terminator.
  $D651,$01 Animation sequence terminator.
N $D652 Sprite #N($D9), Frame #N$01 (control byte).
  $D652,$01 Control data.
  $D653,$01 Frame #N$01 terminator.
N $D654 Sprite #N($D9), Frame #N$02 ($10 bytes).
  $D654,$02 X/ Y position offsets.
  $D656,$0E Pixel/ control data.
  $D664,$01 Frame #N$02 terminator.
N $D665 Sprite #N($D9), Frame #N$03 (control byte).
  $D665,$01 Control data.
  $D666,$01 Frame #N$03 terminator.
N $D667 Sprite #N($D9), Frame #N$04 (control byte).
  $D667,$01 Control data.
  $D668,$01 Animation sequence terminator.
N $D669 Sprite #N($DA), Frame #N$01 ($0E bytes).
  $D669,$02 X/ Y position offsets.
  $D66B,$0C Pixel/ control data.
  $D677,$01 Frame #N$01 terminator.
  $D678,$01 Animation sequence terminator.
N $D679 Sprite #N($DB), Frame #N$01 (control byte).
  $D679,$01 Control data.
  $D67A,$01 Frame #N$01 terminator.
N $D67B Sprite #N($DB), Frame #N$02 ($10 bytes).
  $D67B,$02 X/ Y position offsets.
  $D67D,$0E Pixel/ control data.
  $D68B,$01 Frame #N$02 terminator.
N $D68C Sprite #N($DB), Frame #N$03 (control byte).
  $D68C,$01 Control data.
  $D68D,$01 Frame #N$03 terminator.
N $D68E Sprite #N($DB), Frame #N$04 ($05 bytes).
  $D68E,$02 X/ Y position offsets.
  $D690,$03 Pixel/ control data.
  $D693,$01 Animation sequence terminator.
N $D694 Sprite #N($DC), Frame #N$01.
  $D694,$02 X/ Y position offsets.
  $D696,$08 Pixel data (2 character rows × 4 bytes each).
  $D69E,$01 Frame #N$01 terminator.
  $D69F,$01 Animation sequence terminator.
N $D6A0 Sprite #N($DD), Frame #N$01 (control byte).
  $D6A0,$01 Control data.
  $D6A1,$01 Frame #N$01 terminator.
N $D6A2 Sprite #N($DD), Frame #N$02 ($08 bytes).
  $D6A2,$02 X/ Y position offsets.
  $D6A4,$06 Pixel/ control data.
  $D6AA,$01 Frame #N$02 terminator.
N $D6AB Sprite #N($DD), Frame #N$03 ($12 bytes).
  $D6AB,$02 X/ Y position offsets.
  $D6AD,$10 Pixel/ control data.
  $D6BD,$01 Frame #N$03 terminator.
N $D6BE Sprite #N($DD), Frame #N$04 (control byte).
  $D6BE,$01 Control data.
  $D6BF,$01 Frame #N$04 terminator.
N $D6C0 Sprite #N($DD), Frame #N$05 ($10 bytes).
  $D6C0,$02 X/ Y position offsets.
  $D6C2,$0E Pixel/ control data.
  $D6D0,$01 Frame #N$05 terminator.
  $D6D1,$01 Animation sequence terminator.
N $D6D2 Sprite #N($DE), Frame #N$01.
  $D6D2,$02 X/ Y position offsets.
  $D6D4,$08 Pixel data (2 character rows × 4 bytes each).
  $D6DC,$01 Frame #N$01 terminator.
N $D6DD Sprite #N($DE), Frame #N$02 (control byte).
  $D6DD,$01 Control data.
  $D6DE,$01 Frame #N$02 terminator.
N $D6DF Sprite #N($DE), Frame #N$03 ($10 bytes).
  $D6DF,$02 X/ Y position offsets.
  $D6E1,$0E Pixel/ control data.
  $D6EF,$01 Frame #N$03 terminator.
N $D6F0 Sprite #N($DE), Frame #N$04 (control byte).
  $D6F0,$01 Control data.
  $D6F1,$01 Frame #N$04 terminator.
N $D6F2 Sprite #N($DE), Frame #N$05 ($10 bytes).
  $D6F2,$02 X/ Y position offsets.
  $D6F4,$0E Pixel/ control data.
  $D702,$01 Frame #N$05 terminator.
  $D703,$01 Animation sequence terminator.
N $D704 Sprite #N($DF), Frame #N$01.
  $D704,$02 X/ Y position offsets.
  $D706,$08 Pixel data (2 character rows × 4 bytes each).
  $D70E,$01 Frame #N$01 terminator.
N $D70F Sprite #N($DF), Frame #N$02.
  $D70F,$02 X/ Y position offsets.
  $D711,$08 Pixel data (2 character rows × 4 bytes each).
  $D719,$01 Frame #N$02 terminator.
N $D71A Sprite #N($DF), Frame #N$03 (control byte).
  $D71A,$01 Control data.
  $D71B,$01 Frame #N$03 terminator.
N $D71C Sprite #N($DF), Frame #N$04 ($10 bytes).
  $D71C,$02 X/ Y position offsets.
  $D71E,$0E Pixel/ control data.
  $D72C,$01 Frame #N$04 terminator.
N $D72D Sprite #N($DF), Frame #N$05 (control byte).
  $D72D,$01 Control data.
  $D72E,$01 Frame #N$05 terminator.
N $D72F Sprite #N($DF), Frame #N$06 ($10 bytes).
  $D72F,$02 X/ Y position offsets.
  $D731,$0E Pixel/ control data.
  $D73F,$01 Frame #N$06 terminator.
  $D740,$01 Animation sequence terminator.
  $D741,$01 Frame #N$01 terminator.
N $D742 Sprite #N($E0), Frame #N$02 ($09 bytes).
  $D742,$02 X/ Y position offsets.
  $D744,$07 Pixel/ control data.
  $D74B,$01 Frame #N$02 terminator.
N $D74C Sprite #N($E0), Frame #N$03 (control byte).
  $D74C,$01 Control data.
  $D74D,$01 Frame #N$03 terminator.
N $D74E Sprite #N($E0), Frame #N$04 ($10 bytes).
  $D74E,$02 X/ Y position offsets.
  $D750,$0E Pixel/ control data.
  $D75E,$01 Frame #N$04 terminator.
  $D75F,$01 Animation sequence terminator.
N $D760 Sprite #N($E1), Frame #N$01 (control byte).
  $D760,$01 Control data.
  $D761,$01 Frame #N$01 terminator.
N $D762 Sprite #N($E1), Frame #N$02 ($10 bytes).
  $D762,$02 X/ Y position offsets.
  $D764,$0E Pixel/ control data.
  $D772,$01 Frame #N$02 terminator.
N $D773 Sprite #N($E1), Frame #N$03 (control byte).
  $D773,$01 Control data.
  $D774,$01 Frame #N$03 terminator.
N $D775 Sprite #N($E1), Frame #N$04 ($08 bytes).
  $D775,$02 X/ Y position offsets.
  $D777,$06 Pixel/ control data.
  $D77D,$01 Animation sequence terminator.
N $D77E Sprite #N($E2), Frame #N$01 (control byte).
  $D77E,$01 Control data.
  $D77F,$01 Animation sequence terminator.
N $D780 Sprite #N($E3), Frame #N$01 ($05 bytes).
  $D780,$02 X/ Y position offsets.
  $D782,$03 Pixel/ control data.
  $D785,$01 Frame #N$01 terminator.
  $D786,$01 Animation sequence terminator.
  $D787,$01 Frame #N$01 terminator.
N $D788 Sprite #N($E4), Frame #N$02 ($09 bytes).
  $D788,$02 X/ Y position offsets.
  $D78A,$07 Pixel/ control data.
  $D791,$01 Frame #N$02 terminator.
N $D792 Sprite #N($E4), Frame #N$03 (control byte).
  $D792,$01 Control data.
  $D793,$01 Frame #N$03 terminator.
N $D794 Sprite #N($E4), Frame #N$04 ($10 bytes).
  $D794,$02 X/ Y position offsets.
  $D796,$0E Pixel/ control data.
  $D7A4,$01 Frame #N$04 terminator.
  $D7A5,$01 Animation sequence terminator.
N $D7A6 Sprite #N($E5), Frame #N$01 (control byte).
  $D7A6,$01 Control data.
  $D7A7,$01 Frame #N$01 terminator.
N $D7A8 Sprite #N($E5), Frame #N$02 ($10 bytes).
  $D7A8,$02 X/ Y position offsets.
  $D7AA,$0E Pixel/ control data.
  $D7B8,$01 Frame #N$02 terminator.
N $D7B9 Sprite #N($E5), Frame #N$03 (control byte).
  $D7B9,$01 Control data.
  $D7BA,$01 Frame #N$03 terminator.
N $D7BB Sprite #N($E5), Frame #N$04 ($04 bytes).
  $D7BB,$02 X/ Y position offsets.
  $D7BD,$02 Pixel/ control data.
  $D7BF,$01 Animation sequence terminator.
N $D7C0 Sprite #N($E6), Frame #N$01 (control byte).
  $D7C0,$01 Control data.
  $D7C1,$01 Animation sequence terminator.
N $D7C2 Sprite #N($E7), Frame #N$01 ($09 bytes).
  $D7C2,$02 X/ Y position offsets.
  $D7C4,$07 Pixel/ control data.
  $D7CB,$01 Frame #N$01 terminator.
  $D7CC,$01 Animation sequence terminator.
N $D7CD Sprite #N($E8), Frame #N$01.
  $D7CD,$02 X/ Y position offsets.
  $D7CF,$08 Pixel data (2 character rows × 4 bytes each).
  $D7D7,$01 Frame #N$01 terminator.
N $D7D8 Sprite #N($E8), Frame #N$02 ($04 bytes).
  $D7D8,$02 X/ Y position offsets.
  $D7DA,$02 Pixel/ control data.
  $D7DC,$01 Animation sequence terminator.
N $D7DD Sprite #N($E9), Frame #N$01 ($03 bytes).
  $D7DD,$02 X/ Y position offsets.
  $D7DF,$01 Pixel/ control data.
  $D7E0,$01 Animation sequence terminator.
N $D7E1 Sprite #N($EA), Frame #N$01 (control byte).
  $D7E1,$01 Control data.
  $D7E2,$01 Frame #N$01 terminator.
  $D7E3,$01 Animation sequence terminator.
N $D7E4 Sprite #N($EB), Frame #N$01.
  $D7E4,$02 X/ Y position offsets.
  $D7E6,$08 Pixel data (2 character rows × 4 bytes each).
  $D7EE,$01 Frame #N$01 terminator.
N $D7EF Sprite #N($EB), Frame #N$02.
  $D7EF,$02 X/ Y position offsets.
  $D7F1,$08 Pixel data (2 character rows × 4 bytes each).
  $D7F9,$01 Frame #N$02 terminator.
  $D7FA,$01 Animation sequence terminator.
N $D7FB Sprite #N($EC), Frame #N$01 ($12 bytes).
  $D7FB,$02 X/ Y position offsets.
  $D7FD,$10 Pixel/ control data.
  $D80D,$01 Frame #N$01 terminator.
N $D80E Sprite #N($EC), Frame #N$02 (control byte).
  $D80E,$01 Control data.
  $D80F,$01 Frame #N$02 terminator.
N $D810 Sprite #N($EC), Frame #N$03 ($07 bytes).
  $D810,$02 X/ Y position offsets.
  $D812,$05 Pixel/ control data.
  $D817,$01 Animation sequence terminator.
N $D818 Sprite #N($ED), Frame #N$01 (position only).
  $D818,$02 X/ Y position offsets.
  $D81A,$01 Animation sequence terminator.
N $D81B Sprite #N($EE), Frame #N$01 ($05 bytes).
  $D81B,$02 X/ Y position offsets.
  $D81D,$03 Pixel/ control data.
  $D820,$01 Frame #N$01 terminator.
  $D821,$01 Animation sequence terminator.
N $D822 Sprite #N($EF), Frame #N$01 ($12 bytes).
  $D822,$02 X/ Y position offsets.
  $D824,$10 Pixel/ control data.
  $D834,$01 Frame #N$01 terminator.
N $D835 Sprite #N($EF), Frame #N$02 (control byte).
  $D835,$01 Control data.
  $D836,$01 Frame #N$02 terminator.
N $D837 Sprite #N($EF), Frame #N$03 ($10 bytes).
  $D837,$02 X/ Y position offsets.
  $D839,$0E Pixel/ control data.
  $D847,$01 Frame #N$03 terminator.
  $D848,$01 Animation sequence terminator.
  $D849,$01 Frame #N$01 terminator.
N $D84A Sprite #N($F0), Frame #N$02 ($09 bytes).
  $D84A,$02 X/ Y position offsets.
  $D84C,$07 Pixel/ control data.
  $D853,$01 Frame #N$02 terminator.
N $D854 Sprite #N($F0), Frame #N$03 (control byte).
  $D854,$01 Control data.
  $D855,$01 Frame #N$03 terminator.
N $D856 Sprite #N($F0), Frame #N$04 ($0F bytes).
  $D856,$02 X/ Y position offsets.
  $D858,$0D Pixel/ control data.
  $D865,$01 Frame #N$04 terminator.
  $D866,$01 Frame #N$05 terminator.
N $D867 Sprite #N($F0), Frame #N$06 (control byte).
  $D867,$01 Control data.
  $D868,$01 Frame #N$06 terminator.
N $D869 Sprite #N($F0), Frame #N$07 ($04 bytes).
  $D869,$02 X/ Y position offsets.
  $D86B,$02 Pixel/ control data.
  $D86D,$01 Animation sequence terminator.
N $D86E Sprite #N($F1), Frame #N$01 ($0B bytes).
  $D86E,$02 X/ Y position offsets.
  $D870,$09 Pixel/ control data.
  $D879,$01 Frame #N$01 terminator.
  $D87A,$01 Animation sequence terminator.
N $D87B Sprite #N($F2), Frame #N$01 (control byte).
  $D87B,$01 Control data.
  $D87C,$01 Frame #N$01 terminator.
N $D87D Sprite #N($F2), Frame #N$02 ($10 bytes).
  $D87D,$02 X/ Y position offsets.
  $D87F,$0E Pixel/ control data.
  $D88D,$01 Frame #N$02 terminator.
N $D88E Sprite #N($F2), Frame #N$03 (control byte).
  $D88E,$01 Control data.
  $D88F,$01 Frame #N$03 terminator.
N $D890 Sprite #N($F2), Frame #N$04 ($0F bytes).
  $D890,$02 X/ Y position offsets.
  $D892,$0D Pixel/ control data.
  $D89F,$01 Frame #N$04 terminator.
  $D8A0,$01 Frame #N$05 terminator.
N $D8A1 Sprite #N($F2), Frame #N$06 (control byte).
  $D8A1,$01 Control data.
  $D8A2,$01 Frame #N$06 terminator.
N $D8A3 Sprite #N($F2), Frame #N$07 ($07 bytes).
  $D8A3,$02 X/ Y position offsets.
  $D8A5,$05 Pixel/ control data.
  $D8AA,$01 Animation sequence terminator.
N $D8AB Sprite #N($F3), Frame #N$01 ($08 bytes).
  $D8AB,$02 X/ Y position offsets.
  $D8AD,$06 Pixel/ control data.
  $D8B3,$01 Frame #N$01 terminator.
  $D8B4,$01 Animation sequence terminator.
  $D8B5,$01 Frame #N$01 terminator.
  $D8B6,$01 Frame #N$02 terminator.
N $D8B7 Sprite #N($F4), Frame #N$03 ($10 bytes).
  $D8B7,$02 X/ Y position offsets.
  $D8B9,$0E Pixel/ control data.
  $D8C7,$01 Frame #N$03 terminator.
N $D8C8 Sprite #N($F4), Frame #N$04 (control byte).
  $D8C8,$01 Control data.
  $D8C9,$01 Frame #N$04 terminator.
N $D8CA Sprite #N($F4), Frame #N$05 ($0B bytes).
  $D8CA,$02 X/ Y position offsets.
  $D8CC,$09 Pixel/ control data.
  $D8D5,$01 Frame #N$05 terminator.
N $D8D6 Sprite #N($F4), Frame #N$06 ($04 bytes).
  $D8D6,$02 X/ Y position offsets.
  $D8D8,$02 Pixel/ control data.
  $D8DA,$01 Frame #N$06 terminator.
N $D8DB Sprite #N($F4), Frame #N$07 (control byte).
  $D8DB,$01 Control data.
  $D8DC,$01 Frame #N$07 terminator.
  $D8DD,$01 Animation sequence terminator.
N $D8DE Sprite #N($F5), Frame #N$01 ($0F bytes).
  $D8DE,$02 X/ Y position offsets.
  $D8E0,$0D Pixel/ control data.
  $D8ED,$01 Frame #N$01 terminator.
  $D8EE,$01 Animation sequence terminator.
N $D8EF Sprite #N($F6), Frame #N$01 (control byte).
  $D8EF,$01 Control data.
  $D8F0,$01 Frame #N$01 terminator.
N $D8F1 Sprite #N($F6), Frame #N$02 ($10 bytes).
  $D8F1,$02 X/ Y position offsets.
  $D8F3,$0E Pixel/ control data.
  $D901,$01 Frame #N$02 terminator.
N $D902 Sprite #N($F6), Frame #N$03 (control byte).
  $D902,$01 Control data.
  $D903,$01 Frame #N$03 terminator.
N $D904 Sprite #N($F6), Frame #N$04 ($0B bytes).
  $D904,$02 X/ Y position offsets.
  $D906,$09 Pixel/ control data.
  $D90F,$01 Frame #N$04 terminator.
N $D910 Sprite #N($F6), Frame #N$05 ($04 bytes).
  $D910,$02 X/ Y position offsets.
  $D912,$02 Pixel/ control data.
  $D914,$01 Frame #N$05 terminator.
N $D915 Sprite #N($F6), Frame #N$06 (control byte).
  $D915,$01 Control data.
  $D916,$01 Frame #N$06 terminator.
N $D917 Sprite #N($F6), Frame #N$07 ($03 bytes).
  $D917,$02 X/ Y position offsets.
  $D919,$01 Pixel/ control data.
  $D91A,$01 Animation sequence terminator.
N $D91B Sprite #N($F7), Frame #N$01 ($0C bytes).
  $D91B,$02 X/ Y position offsets.
  $D91D,$0A Pixel/ control data.
  $D927,$01 Frame #N$01 terminator.
  $D928,$01 Animation sequence terminator.
N $D929 Sprite #N($F8), Frame #N$01 (control byte).
  $D929,$01 Control data.
  $D92A,$01 Frame #N$01 terminator.
  $D92B,$01 Animation sequence terminator.
N $D92C Sprite #N($F9), Frame #N$01 ($0C bytes).
  $D92C,$02 X/ Y position offsets.
  $D92E,$0A Pixel/ control data.
  $D938,$01 Animation sequence terminator.
  $D939,$01 Animation sequence terminator.
  $D93A,$01 Animation sequence terminator.
  $D93B,$01 Frame #N$01 terminator.
N $D93C Sprite #N($FC), Frame #N$02 (control byte).
  $D93C,$01 Control data.
  $D93D,$01 Frame #N$02 terminator.
N $D93E Sprite #N($FC), Frame #N$03 ($10 bytes).
  $D93E,$02 X/ Y position offsets.
  $D940,$0E Pixel/ control data.
  $D94E,$01 Frame #N$03 terminator.
  $D94F,$01 Animation sequence terminator.
N $D950 Sprite #N($FD), Frame #N$01 (control byte).
  $D950,$01 Control data.
  $D951,$01 Frame #N$01 terminator.
N $D952 Sprite #N($FD), Frame #N$02 ($10 bytes).
  $D952,$02 X/ Y position offsets.
  $D954,$0E Pixel/ control data.
  $D962,$01 Frame #N$02 terminator.
N $D963 Sprite #N($FD), Frame #N$03 (control byte).
  $D963,$01 Control data.
  $D964,$01 Frame #N$03 terminator.
N $D965 Sprite #N($FD), Frame #N$04 ($03 bytes).
  $D965,$02 X/ Y position offsets.
  $D967,$01 Pixel/ control data.
  $D968,$01 Frame #N$04 terminator.
N $D969 Sprite #N($FD), Frame #N$05 ($08 bytes).
  $D969,$02 X/ Y position offsets.
  $D96B,$06 Pixel/ control data.
  $D971,$01 Frame #N$05 terminator.
N $D972 Sprite #N($FD), Frame #N$06 ($03 bytes).
  $D972,$02 X/ Y position offsets.
  $D974,$01 Pixel/ control data.
  $D975,$01 Frame #N$06 terminator.
  $D976,$01 Animation sequence terminator.
N $D977 Sprite #N($FE), Frame #N$01 (control byte).
  $D977,$01 Control data.
  $D978,$01 Frame #N$01 terminator.
N $D979 Sprite #N($FE), Frame #N$02.
  $D979,$02 X/ Y position offsets.
  $D97B,$08 Pixel data (2 character rows × 4 bytes each).
  $D983,$01 Animation sequence terminator.
N $D984 Sprite #N($FF), Frame #N$01 ($03 bytes).
  $D984,$02 X/ Y position offsets.
  $D986,$01 Pixel/ control data.
  $D987,$01 Animation sequence terminator.
N $D988 Sprite #N($100), Frame #N$01 (control byte).
  $D988,$01 Control data.
  $D989,$01 Frame #N$01 terminator.
  $D98A,$01 Frame #N$02 terminator.
N $D98B Sprite #N($100), Frame #N$03 ($19 bytes).
  $D98B,$02 X/ Y position offsets.
  $D98D,$17 Pixel/ control data.
  $D9A4,$01 Frame #N$03 terminator.
  $D9A5,$01 Frame #N$04 terminator.
  $D9A6,$01 Frame #N$05 terminator.
N $D9A7 Sprite #N($100), Frame #N$06 ($10 bytes).
  $D9A7,$02 X/ Y position offsets.
  $D9A9,$0E Pixel/ control data.
  $D9B7,$01 Frame #N$06 terminator.
  $D9B8,$01 Frame #N$07 terminator.
  $D9B9,$01 Frame #N$08 terminator.
N $D9BA Sprite #N($100), Frame #N$09 ($10 bytes).
  $D9BA,$02 X/ Y position offsets.
  $D9BC,$0E Pixel/ control data.
  $D9CA,$01 Frame #N$09 terminator.
  $D9CB,$01 Animation sequence terminator.
N $D9CC Sprite #N($101), Frame #N$01 ($15 bytes).
  $D9CC,$02 X/ Y position offsets.
  $D9CE,$13 Pixel/ control data.
  $D9E1,$01 Frame #N$01 terminator.
N $D9E2 Sprite #N($101), Frame #N$02 ($04 bytes).
  $D9E2,$02 X/ Y position offsets.
  $D9E4,$02 Pixel/ control data.
  $D9E6,$01 Frame #N$02 terminator.
  $D9E7,$01 Frame #N$03 terminator.
  $D9E8,$01 Frame #N$04 terminator.
N $D9E9 Sprite #N($101), Frame #N$05 ($10 bytes).
  $D9E9,$02 X/ Y position offsets.
  $D9EB,$0E Pixel/ control data.
  $D9F9,$01 Frame #N$05 terminator.
  $D9FA,$01 Frame #N$06 terminator.
  $D9FB,$01 Frame #N$07 terminator.
N $D9FC Sprite #N($101), Frame #N$08 ($0F bytes).
  $D9FC,$02 X/ Y position offsets.
  $D9FE,$0D Pixel/ control data.
  $DA0B,$01 Animation sequence terminator.
  $DA0C,$01 Frame #N$01 terminator.
  $DA0D,$01 Frame #N$02 terminator.
  $DA0E,$01 Frame #N$03 terminator.
N $DA0F Sprite #N($102), Frame #N$04 ($10 bytes).
  $DA0F,$02 X/ Y position offsets.
  $DA11,$0E Pixel/ control data.
  $DA1F,$01 Frame #N$04 terminator.
  $DA20,$01 Animation sequence terminator.
  $DA21,$01 Frame #N$01 terminator.
N $DA22 Sprite #N($103), Frame #N$02 ($19 bytes).
  $DA22,$02 X/ Y position offsets.
  $DA24,$17 Pixel/ control data.
  $DA3B,$01 Frame #N$02 terminator.
  $DA3C,$01 Frame #N$03 terminator.
N $DA3D Sprite #N($103), Frame #N$04 ($19 bytes).
  $DA3D,$02 X/ Y position offsets.
  $DA3F,$17 Pixel/ control data.
  $DA56,$01 Frame #N$04 terminator.
  $DA57,$01 Frame #N$05 terminator.
  $DA58,$01 Frame #N$06 terminator.
N $DA59 Sprite #N($103), Frame #N$07 ($10 bytes).
  $DA59,$02 X/ Y position offsets.
  $DA5B,$0E Pixel/ control data.
  $DA69,$01 Frame #N$07 terminator.
  $DA6A,$01 Animation sequence terminator.
  $DA6B,$01 Frame #N$01 terminator.
N $DA6C Sprite #N($104), Frame #N$02 ($03 bytes).
  $DA6C,$02 X/ Y position offsets.
  $DA6E,$01 Pixel/ control data.
  $DA6F,$01 Animation sequence terminator.
N $DA70 Sprite #N($105), Frame #N$01 ($03 bytes).
  $DA70,$02 X/ Y position offsets.
  $DA72,$01 Pixel/ control data.
  $DA73,$01 Animation sequence terminator.
N $DA74 Sprite #N($106), Frame #N$01 ($03 bytes).
  $DA74,$02 X/ Y position offsets.
  $DA76,$01 Pixel/ control data.
  $DA77,$01 Animation sequence terminator.
  $DA78,$01 Animation sequence terminator.
N $DA79 Sprite #N($108), Frame #N$01 ($0C bytes).
  $DA79,$02 X/ Y position offsets.
  $DA7B,$0A Pixel/ control data.
  $DA85,$01 Frame #N$01 terminator.
  $DA86,$01 Frame #N$02 terminator.
N $DA87 Sprite #N($108), Frame #N$03 ($19 bytes).
  $DA87,$02 X/ Y position offsets.
  $DA89,$17 Pixel/ control data.
  $DAA0,$01 Frame #N$03 terminator.
  $DAA1,$01 Frame #N$04 terminator.
  $DAA2,$01 Frame #N$05 terminator.
N $DAA3 Sprite #N($108), Frame #N$06 ($10 bytes).
  $DAA3,$02 X/ Y position offsets.
  $DAA5,$0E Pixel/ control data.
  $DAB3,$01 Frame #N$06 terminator.
  $DAB4,$01 Animation sequence terminator.
  $DAB5,$01 Frame #N$01 terminator.
  $DAB6,$01 Frame #N$02 terminator.
N $DAB7 Sprite #N($109), Frame #N$03 ($06 bytes).
  $DAB7,$02 X/ Y position offsets.
  $DAB9,$04 Pixel/ control data.
  $DABD,$01 Animation sequence terminator.
N $DABE Sprite #N($10A), Frame #N$01 ($09 bytes).
  $DABE,$02 X/ Y position offsets.
  $DAC0,$07 Pixel/ control data.
  $DAC7,$01 Frame #N$01 terminator.
  $DAC8,$01 Frame #N$02 terminator.
N $DAC9 Sprite #N($10A), Frame #N$03 ($19 bytes).
  $DAC9,$02 X/ Y position offsets.
  $DACB,$17 Pixel/ control data.
  $DAE2,$01 Frame #N$03 terminator.
  $DAE3,$01 Frame #N$04 terminator.
N $DAE4 Sprite #N($10A), Frame #N$05 ($19 bytes).
  $DAE4,$02 X/ Y position offsets.
  $DAE6,$17 Pixel/ control data.
  $DAFD,$01 Frame #N$05 terminator.
  $DAFE,$01 Frame #N$06 terminator.
N $DAFF Sprite #N($10A), Frame #N$07 ($09 bytes).
  $DAFF,$02 X/ Y position offsets.
  $DB01,$07 Pixel/ control data.
  $DB08,$01 Frame #N$07 terminator.
  $DB09,$01 Animation sequence terminator.
  $DB0A,$01 Frame #N$01 terminator.
  $DB0B,$01 Frame #N$02 terminator.
N $DB0C Sprite #N($10B), Frame #N$03 ($0F bytes).
  $DB0C,$02 X/ Y position offsets.
  $DB0E,$0D Pixel/ control data.
  $DB1B,$01 Animation sequence terminator.
  $DB1C,$01 Frame #N$01 terminator.
  $DB1D,$01 Frame #N$02 terminator.
  $DB1E,$01 Frame #N$03 terminator.
N $DB1F Sprite #N($10C), Frame #N$04 ($05 bytes).
  $DB1F,$02 X/ Y position offsets.
  $DB21,$03 Pixel/ control data.
  $DB24,$01 Animation sequence terminator.
N $DB25 Sprite #N($10D), Frame #N$01.
  $DB25,$02 X/ Y position offsets.
  $DB27,$08 Pixel data (2 character rows × 4 bytes each).
  $DB2F,$01 Frame #N$01 terminator.
  $DB30,$01 Frame #N$02 terminator.
  $DB31,$01 Frame #N$03 terminator.
N $DB32 Sprite #N($10D), Frame #N$04 ($10 bytes).
  $DB32,$02 X/ Y position offsets.
  $DB34,$0E Pixel/ control data.
  $DB42,$01 Frame #N$04 terminator.
  $DB43,$01 Frame #N$05 terminator.
N $DB44 Sprite #N($10D), Frame #N$06 ($09 bytes).
  $DB44,$02 X/ Y position offsets.
  $DB46,$07 Pixel/ control data.
  $DB4D,$01 Frame #N$06 terminator.
  $DB4E,$01 Animation sequence terminator.
  $DB4F,$01 Frame #N$01 terminator.
N $DB50 Sprite #N($10E), Frame #N$02 ($06 bytes).
  $DB50,$02 X/ Y position offsets.
  $DB52,$04 Pixel/ control data.
  $DB56,$01 Animation sequence terminator.
  $DB57,$01 Animation sequence terminator.
N $DB58 Sprite #N($110), Frame #N$01 ($09 bytes).
  $DB58,$02 X/ Y position offsets.
  $DB5A,$07 Pixel/ control data.
  $DB61,$01 Frame #N$01 terminator.
  $DB62,$01 Frame #N$02 terminator.
N $DB63 Sprite #N($110), Frame #N$03 ($19 bytes).
  $DB63,$02 X/ Y position offsets.
  $DB65,$17 Pixel/ control data.
  $DB7C,$01 Frame #N$03 terminator.
  $DB7D,$01 Frame #N$04 terminator.
N $DB7E Sprite #N($110), Frame #N$05 ($19 bytes).
  $DB7E,$02 X/ Y position offsets.
  $DB80,$17 Pixel/ control data.
  $DB97,$01 Frame #N$05 terminator.
  $DB98,$01 Animation sequence terminator.
  $DB99,$01 Frame #N$01 terminator.
N $DB9A Sprite #N($111), Frame #N$02 ($11 bytes).
  $DB9A,$02 X/ Y position offsets.
  $DB9C,$0F Pixel/ control data.
  $DBAB,$01 Frame #N$02 terminator.
  $DBAC,$01 Frame #N$03 terminator.
N $DBAD Sprite #N($111), Frame #N$04 ($03 bytes).
  $DBAD,$02 X/ Y position offsets.
  $DBAF,$01 Pixel/ control data.
  $DBB0,$01 Animation sequence terminator.
  $DBB1,$01 Animation sequence terminator.
  $DBB2,$01 Animation sequence terminator.
N $DBB3 Sprite #N($114), Frame #N$01 (control byte).
  $DBB3,$01 Control data.
  $DBB4,$01 Animation sequence terminator.
N $DBB5 Sprite #N($115), Frame #N$01 ($11 bytes).
  $DBB5,$02 X/ Y position offsets.
  $DBB7,$0F Pixel/ control data.
  $DBC6,$01 Frame #N$01 terminator.
  $DBC7,$01 Frame #N$02 terminator.
N $DBC8 Sprite #N($115), Frame #N$03 ($19 bytes).
  $DBC8,$02 X/ Y position offsets.
  $DBCA,$17 Pixel/ control data.
  $DBE1,$01 Frame #N$03 terminator.
  $DBE2,$01 Animation sequence terminator.
  $DBE3,$01 Frame #N$01 terminator.
N $DBE4 Sprite #N($116), Frame #N$02 ($11 bytes).
  $DBE4,$02 X/ Y position offsets.
  $DBE6,$0F Pixel/ control data.
  $DBF5,$01 Frame #N$02 terminator.
  $DBF6,$01 Frame #N$03 terminator.
  $DBF7,$01 Frame #N$04 terminator.
N $DBF8 Sprite #N($116), Frame #N$05 ($16 bytes).
  $DBF8,$02 X/ Y position offsets.
  $DBFA,$14 Pixel/ control data.
  $DC0E,$01 Animation sequence terminator.
N $DC0F Sprite #N($117), Frame #N$01 (control byte).
  $DC0F,$01 Control data.
  $DC10,$01 Frame #N$01 terminator.
  $DC11,$01 Frame #N$02 terminator.
N $DC12 Sprite #N($117), Frame #N$03 ($19 bytes).
  $DC12,$02 X/ Y position offsets.
  $DC14,$17 Pixel/ control data.
  $DC2B,$01 Frame #N$03 terminator.
  $DC2C,$01 Animation sequence terminator.
  $DC2D,$01 Frame #N$01 terminator.
N $DC2E Sprite #N($118), Frame #N$02 ($05 bytes).
  $DC2E,$02 X/ Y position offsets.
  $DC30,$03 Pixel/ control data.
  $DC33,$01 Animation sequence terminator.
N $DC34 Sprite #N($119), Frame #N$01 ($07 bytes).
  $DC34,$02 X/ Y position offsets.
  $DC36,$05 Pixel/ control data.
  $DC3B,$01 Animation sequence terminator.
N $DC3C Sprite #N($11A), Frame #N$01 ($0B bytes).
  $DC3C,$02 X/ Y position offsets.
  $DC3E,$09 Pixel/ control data.
  $DC47,$01 Frame #N$01 terminator.
  $DC48,$01 Frame #N$02 terminator.
N $DC49 Sprite #N($11A), Frame #N$03 ($19 bytes).
  $DC49,$02 X/ Y position offsets.
  $DC4B,$17 Pixel/ control data.
  $DC62,$01 Frame #N$03 terminator.
  $DC63,$01 Frame #N$04 terminator.
N $DC64 Sprite #N($11A), Frame #N$05 ($05 bytes).
  $DC64,$02 X/ Y position offsets.
  $DC66,$03 Pixel/ control data.
  $DC69,$01 Animation sequence terminator.
N $DC6A Sprite #N($11B), Frame #N$01 ($0B bytes).
  $DC6A,$02 X/ Y position offsets.
  $DC6C,$09 Pixel/ control data.
  $DC75,$01 Frame #N$01 terminator.
  $DC76,$01 Frame #N$02 terminator.
  $DC77,$01 Frame #N$03 terminator.
N $DC78 Sprite #N($11B), Frame #N$04 ($10 bytes).
  $DC78,$02 X/ Y position offsets.
  $DC7A,$0E Pixel/ control data.
  $DC88,$01 Frame #N$04 terminator.
  $DC89,$01 Animation sequence terminator.
  $DC8A,$01 Frame #N$01 terminator.
N $DC8B Sprite #N($11C), Frame #N$02 ($09 bytes).
  $DC8B,$02 X/ Y position offsets.
  $DC8D,$07 Pixel/ control data.
  $DC94,$01 Frame #N$02 terminator.
  $DC95,$01 Frame #N$03 terminator.
  $DC96,$01 Frame #N$04 terminator.
N $DC97 Sprite #N($11C), Frame #N$05 (position only).
  $DC97,$02 X/ Y position offsets.
  $DC99,$01 Animation sequence terminator.
  $DC9A,$01 Animation sequence terminator.
  $DC9B,$01 Animation sequence terminator.
N $DC9C Sprite #N($11F), Frame #N$01 ($0B bytes).
  $DC9C,$02 X/ Y position offsets.
  $DC9E,$09 Pixel/ control data.
  $DCA7,$01 Frame #N$01 terminator.
  $DCA8,$01 Frame #N$02 terminator.
  $DCA9,$01 Frame #N$03 terminator.
N $DCAA Sprite #N($11F), Frame #N$04 ($10 bytes).
  $DCAA,$02 X/ Y position offsets.
  $DCAC,$0E Pixel/ control data.
  $DCBA,$01 Frame #N$04 terminator.
  $DCBB,$01 Frame #N$05 terminator.
  $DCBC,$01 Frame #N$06 terminator.
N $DCBD Sprite #N($11F), Frame #N$07 ($10 bytes).
  $DCBD,$02 X/ Y position offsets.
  $DCBF,$0E Pixel/ control data.
  $DCCD,$01 Frame #N$07 terminator.
  $DCCE,$01 Frame #N$08 terminator.
  $DCCF,$01 Frame #N$09 terminator.
N $DCD0 Sprite #N($11F), Frame #N$0A ($10 bytes).
  $DCD0,$02 X/ Y position offsets.
  $DCD2,$0E Pixel/ control data.
  $DCE0,$01 Frame #N$0A terminator.
  $DCE1,$01 Animation sequence terminator.
  $DCE2,$01 Frame #N$01 terminator.
N $DCE3 Sprite #N($120), Frame #N$02 ($0D bytes).
  $DCE3,$02 X/ Y position offsets.
  $DCE5,$0B Pixel/ control data.
  $DCF0,$01 Animation sequence terminator.
  $DCF1,$01 Animation sequence terminator.
  $DCF2,$01 Animation sequence terminator.
N $DCF3 Sprite #N($123), Frame #N$01 (control byte).
  $DCF3,$01 Control data.
  $DCF4,$01 Frame #N$01 terminator.
  $DCF5,$01 Frame #N$02 terminator.
  $DCF6,$01 Frame #N$03 terminator.
N $DCF7 Sprite #N($123), Frame #N$04 ($18 bytes).
  $DCF7,$02 X/ Y position offsets.
  $DCF9,$16 Pixel/ control data.
  $DD0F,$01 Frame #N$04 terminator.
  $DD10,$01 Frame #N$05 terminator.
  $DD11,$01 Frame #N$06 terminator.
N $DD12 Sprite #N($123), Frame #N$07 ($10 bytes).
  $DD12,$02 X/ Y position offsets.
  $DD14,$0E Pixel/ control data.
  $DD22,$01 Frame #N$07 terminator.
  $DD23,$01 Animation sequence terminator.
  $DD24,$01 Frame #N$01 terminator.
N $DD25 Sprite #N($124), Frame #N$02 ($0D bytes).
  $DD25,$02 X/ Y position offsets.
  $DD27,$0B Pixel/ control data.
  $DD32,$01 Animation sequence terminator.
  $DD33,$01 Animation sequence terminator.
  $DD34,$01 Animation sequence terminator.
N $DD35 Sprite #N($127), Frame #N$01 (control byte).
  $DD35,$01 Control data.
  $DD36,$01 Frame #N$01 terminator.
  $DD37,$01 Frame #N$02 terminator.
  $DD38,$01 Frame #N$03 terminator.
N $DD39 Sprite #N($127), Frame #N$04 ($18 bytes).
  $DD39,$02 X/ Y position offsets.
  $DD3B,$16 Pixel/ control data.
  $DD51,$01 Frame #N$04 terminator.
  $DD52,$01 Frame #N$05 terminator.
N $DD53 Sprite #N($127), Frame #N$06 ($19 bytes).
  $DD53,$02 X/ Y position offsets.
  $DD55,$17 Pixel/ control data.
  $DD6C,$01 Frame #N$06 terminator.
  $DD6D,$01 Frame #N$07 terminator.
N $DD6E Sprite #N($127), Frame #N$08 ($0B bytes).
  $DD6E,$02 X/ Y position offsets.
  $DD70,$09 Pixel/ control data.
  $DD79,$01 Animation sequence terminator.
N $DD7A Sprite #N($128), Frame #N$01 ($05 bytes).
  $DD7A,$02 X/ Y position offsets.
  $DD7C,$03 Pixel/ control data.
  $DD7F,$01 Frame #N$01 terminator.
  $DD80,$01 Animation sequence terminator.
N $DD81 Sprite #N($129), Frame #N$01 (control byte).
  $DD81,$01 Control data.
  $DD82,$01 Frame #N$01 terminator.
N $DD83 Sprite #N($129), Frame #N$02 (position only).
  $DD83,$02 X/ Y position offsets.
  $DD85,$01 Animation sequence terminator.
N $DD86 Sprite #N($12A), Frame #N$01 ($05 bytes).
  $DD86,$02 X/ Y position offsets.
  $DD88,$03 Pixel/ control data.
  $DD8B,$01 Frame #N$01 terminator.
  $DD8C,$01 Frame #N$02 terminator.
N $DD8D Sprite #N($12A), Frame #N$03 ($11 bytes).
  $DD8D,$02 X/ Y position offsets.
  $DD8F,$0F Pixel/ control data.
  $DD9E,$01 Frame #N$03 terminator.
  $DD9F,$01 Frame #N$04 terminator.
  $DDA0,$01 Frame #N$05 terminator.
N $DDA1 Sprite #N($12A), Frame #N$06 ($10 bytes).
  $DDA1,$02 X/ Y position offsets.
  $DDA3,$0E Pixel/ control data.
  $DDB1,$01 Frame #N$06 terminator.
  $DDB2,$01 Frame #N$07 terminator.
  $DDB3,$01 Frame #N$08 terminator.
N $DDB4 Sprite #N($12A), Frame #N$09 ($10 bytes).
  $DDB4,$02 X/ Y position offsets.
  $DDB6,$0E Pixel/ control data.
  $DDC4,$01 Frame #N$09 terminator.
N $DDC5 Sprite #N($12A), Frame #N$0A.
  $DDC5,$02 X/ Y position offsets.
  $DDC7,$08 Pixel data (2 character rows × 4 bytes each).
  $DDCF,$01 Frame #N$0A terminator.
  $DDD0,$01 Frame #N$0B terminator.
N $DDD1 Sprite #N($12A), Frame #N$0C ($09 bytes).
  $DDD1,$02 X/ Y position offsets.
  $DDD3,$07 Pixel/ control data.
  $DDDA,$01 Frame #N$0C terminator.
  $DDDB,$01 Frame #N$0D terminator.
N $DDDC Sprite #N($12A), Frame #N$0E ($11 bytes).
  $DDDC,$02 X/ Y position offsets.
  $DDDE,$0F Pixel/ control data.
  $DDED,$01 Frame #N$0E terminator.
  $DDEE,$01 Animation sequence terminator.
N $DDEF Sprite #N($12B), Frame #N$01.
  $DDEF,$02 X/ Y position offsets.
  $DDF1,$08 Pixel data (2 character rows × 4 bytes each).
  $DDF9,$01 Frame #N$01 terminator.
  $DDFA,$01 Frame #N$02 terminator.
N $DDFB Sprite #N($12B), Frame #N$03 ($09 bytes).
  $DDFB,$02 X/ Y position offsets.
  $DDFD,$07 Pixel/ control data.
  $DE04,$01 Frame #N$03 terminator.
  $DE05,$01 Frame #N$04 terminator.
  $DE06,$01 Frame #N$05 terminator.
N $DE07 Sprite #N($12B), Frame #N$06 ($10 bytes).
  $DE07,$02 X/ Y position offsets.
  $DE09,$0E Pixel/ control data.
  $DE17,$01 Frame #N$06 terminator.
  $DE18,$01 Frame #N$07 terminator.
N $DE19 Sprite #N($12B), Frame #N$08 ($09 bytes).
  $DE19,$02 X/ Y position offsets.
  $DE1B,$07 Pixel/ control data.
  $DE22,$01 Frame #N$08 terminator.
N $DE23 Sprite #N($12B), Frame #N$09 ($05 bytes).
  $DE23,$02 X/ Y position offsets.
  $DE25,$03 Pixel/ control data.
  $DE28,$01 Animation sequence terminator.
N $DE29 Sprite #N($12C), Frame #N$01 ($04 bytes).
  $DE29,$02 X/ Y position offsets.
  $DE2B,$02 Pixel/ control data.
  $DE2D,$01 Frame #N$01 terminator.
  $DE2E,$01 Frame #N$02 terminator.
N $DE2F Sprite #N($12C), Frame #N$03 ($09 bytes).
  $DE2F,$02 X/ Y position offsets.
  $DE31,$07 Pixel/ control data.
  $DE38,$01 Animation sequence terminator.
  $DE39,$01 Animation sequence terminator.
  $DE3A,$01 Animation sequence terminator.
  $DE3B,$01 Animation sequence terminator.
  $DE3C,$01 Animation sequence terminator.
  $DE3D,$01 Animation sequence terminator.
N $DE3E Sprite #N($132), Frame #N$01 (position only).
  $DE3E,$02 X/ Y position offsets.
  $DE40,$01 Frame #N$01 terminator.
  $DE41,$01 Frame #N$02 terminator.
  $DE42,$01 Frame #N$03 terminator.
N $DE43 Sprite #N($132), Frame #N$04 ($10 bytes).
  $DE43,$02 X/ Y position offsets.
  $DE45,$0E Pixel/ control data.
  $DE53,$01 Frame #N$04 terminator.
  $DE54,$01 Animation sequence terminator.
N $DE55 Sprite #N($133), Frame #N$01 (control byte).
  $DE55,$01 Control data.
  $DE56,$01 Frame #N$01 terminator.
N $DE57 Sprite #N($133), Frame #N$02 (position only).
  $DE57,$02 X/ Y position offsets.
  $DE59,$01 Animation sequence terminator.
N $DE5A Sprite #N($134), Frame #N$01 ($05 bytes).
  $DE5A,$02 X/ Y position offsets.
  $DE5C,$03 Pixel/ control data.
  $DE5F,$01 Frame #N$01 terminator.
  $DE60,$01 Frame #N$02 terminator.
N $DE61 Sprite #N($134), Frame #N$03 ($11 bytes).
  $DE61,$02 X/ Y position offsets.
  $DE63,$0F Pixel/ control data.
  $DE72,$01 Frame #N$03 terminator.
  $DE73,$01 Frame #N$04 terminator.
  $DE74,$01 Frame #N$05 terminator.
N $DE75 Sprite #N($134), Frame #N$06 ($10 bytes).
  $DE75,$02 X/ Y position offsets.
  $DE77,$0E Pixel/ control data.
  $DE85,$01 Frame #N$06 terminator.
  $DE86,$01 Frame #N$07 terminator.
  $DE87,$01 Frame #N$08 terminator.
N $DE88 Sprite #N($134), Frame #N$09 ($10 bytes).
  $DE88,$02 X/ Y position offsets.
  $DE8A,$0E Pixel/ control data.
  $DE98,$01 Frame #N$09 terminator.
  $DE99,$01 Frame #N$0A terminator.
N $DE9A Sprite #N($134), Frame #N$0B ($04 bytes).
  $DE9A,$02 X/ Y position offsets.
  $DE9C,$02 Pixel/ control data.
  $DE9E,$01 Animation sequence terminator.
N $DE9F Sprite #N($135), Frame #N$01 ($04 bytes).
  $DE9F,$02 X/ Y position offsets.
  $DEA1,$02 Pixel/ control data.
  $DEA3,$01 Frame #N$01 terminator.
  $DEA4,$01 Frame #N$02 terminator.
N $DEA5 Sprite #N($135), Frame #N$03 ($19 bytes).
  $DEA5,$02 X/ Y position offsets.
  $DEA7,$17 Pixel/ control data.
  $DEBE,$01 Frame #N$03 terminator.
  $DEBF,$01 Frame #N$04 terminator.
N $DEC0 Sprite #N($135), Frame #N$05 ($19 bytes).
  $DEC0,$02 X/ Y position offsets.
  $DEC2,$17 Pixel/ control data.
  $DED9,$01 Frame #N$05 terminator.
  $DEDA,$01 Animation sequence terminator.
N $DEDB Sprite #N($136), Frame #N$01.
  $DEDB,$02 X/ Y position offsets.
  $DEDD,$08 Pixel data (2 character rows × 4 bytes each).
  $DEE5,$01 Frame #N$01 terminator.
  $DEE6,$01 Frame #N$02 terminator.
N $DEE7 Sprite #N($136), Frame #N$03 ($09 bytes).
  $DEE7,$02 X/ Y position offsets.
  $DEE9,$07 Pixel/ control data.
  $DEF0,$01 Frame #N$03 terminator.
  $DEF1,$01 Frame #N$04 terminator.
  $DEF2,$01 Frame #N$05 terminator.
N $DEF3 Sprite #N($136), Frame #N$06 ($10 bytes).
  $DEF3,$02 X/ Y position offsets.
  $DEF5,$0E Pixel/ control data.
  $DF03,$01 Frame #N$06 terminator.
  $DF04,$01 Frame #N$07 terminator.
N $DF05 Sprite #N($136), Frame #N$08 ($09 bytes).
  $DF05,$02 X/ Y position offsets.
  $DF07,$07 Pixel/ control data.
  $DF0E,$01 Frame #N$08 terminator.
N $DF0F Sprite #N($136), Frame #N$09.
  $DF0F,$02 X/ Y position offsets.
  $DF11,$08 Pixel data (2 character rows × 4 bytes each).
  $DF19,$01 Frame #N$09 terminator.
  $DF1A,$01 Frame #N$0A terminator.
N $DF1B Sprite #N($136), Frame #N$0B ($19 bytes).
  $DF1B,$02 X/ Y position offsets.
  $DF1D,$17 Pixel/ control data.
  $DF34,$01 Frame #N$0B terminator.
  $DF35,$01 Animation sequence terminator.
N $DF36 Sprite #N($137), Frame #N$01.
  $DF36,$02 X/ Y position offsets.
  $DF38,$08 Pixel data (2 character rows × 4 bytes each).
  $DF40,$01 Frame #N$01 terminator.
  $DF41,$01 Frame #N$02 terminator.
N $DF42 Sprite #N($137), Frame #N$03 ($09 bytes).
  $DF42,$02 X/ Y position offsets.
  $DF44,$07 Pixel/ control data.
  $DF4B,$01 Frame #N$03 terminator.
  $DF4C,$01 Frame #N$04 terminator.
  $DF4D,$01 Frame #N$05 terminator.
N $DF4E Sprite #N($137), Frame #N$06 ($10 bytes).
  $DF4E,$02 X/ Y position offsets.
  $DF50,$0E Pixel/ control data.
  $DF5E,$01 Frame #N$06 terminator.
  $DF5F,$01 Frame #N$07 terminator.
N $DF60 Sprite #N($137), Frame #N$08 ($09 bytes).
  $DF60,$02 X/ Y position offsets.
  $DF62,$07 Pixel/ control data.
  $DF69,$01 Frame #N$08 terminator.
N $DF6A Sprite #N($137), Frame #N$09 (control byte).
  $DF6A,$01 Control data.
  $DF6B,$01 Frame #N$09 terminator.
N $DF6C Sprite #N($137), Frame #N$0A ($10 bytes).
  $DF6C,$02 X/ Y position offsets.
  $DF6E,$0E Pixel/ control data.
  $DF7C,$01 Frame #N$0A terminator.
  $DF7D,$01 Frame #N$0B terminator.
N $DF7E Sprite #N($137), Frame #N$0C ($19 bytes).
  $DF7E,$02 X/ Y position offsets.
  $DF80,$17 Pixel/ control data.
  $DF97,$01 Frame #N$0C terminator.
  $DF98,$01 Animation sequence terminator.
N $DF99 Sprite #N($138), Frame #N$01.
  $DF99,$02 X/ Y position offsets.
  $DF9B,$08 Pixel data (2 character rows × 4 bytes each).
  $DFA3,$01 Frame #N$01 terminator.
  $DFA4,$01 Frame #N$02 terminator.
N $DFA5 Sprite #N($138), Frame #N$03 ($09 bytes).
  $DFA5,$02 X/ Y position offsets.
  $DFA7,$07 Pixel/ control data.
  $DFAE,$01 Frame #N$03 terminator.
  $DFAF,$01 Frame #N$04 terminator.
  $DFB0,$01 Frame #N$05 terminator.
N $DFB1 Sprite #N($138), Frame #N$06 ($10 bytes).
  $DFB1,$02 X/ Y position offsets.
  $DFB3,$0E Pixel/ control data.
  $DFC1,$01 Frame #N$06 terminator.
  $DFC2,$01 Frame #N$07 terminator.
N $DFC3 Sprite #N($138), Frame #N$08 ($09 bytes).
  $DFC3,$02 X/ Y position offsets.
  $DFC5,$07 Pixel/ control data.
  $DFCC,$01 Frame #N$08 terminator.
N $DFCD Sprite #N($138), Frame #N$09.
  $DFCD,$02 X/ Y position offsets.
  $DFCF,$08 Pixel data (2 character rows × 4 bytes each).
  $DFD7,$01 Frame #N$09 terminator.
  $DFD8,$01 Frame #N$0A terminator.
N $DFD9 Sprite #N($138), Frame #N$0B (control byte).
  $DFD9,$01 Control data.
  $DFDA,$01 Animation sequence terminator.
N $DFDB Sprite #N($139), Frame #N$01 ($07 bytes).
  $DFDB,$02 X/ Y position offsets.
  $DFDD,$05 Pixel/ control data.
  $DFE2,$01 Frame #N$01 terminator.
  $DFE3,$01 Frame #N$02 terminator.
N $DFE4 Sprite #N($139), Frame #N$03 ($09 bytes).
  $DFE4,$02 X/ Y position offsets.
  $DFE6,$07 Pixel/ control data.
  $DFED,$01 Frame #N$03 terminator.
  $DFEE,$01 Animation sequence terminator.
N $DFEF Sprite #N($13A), Frame #N$01 ($04 bytes).
  $DFEF,$02 X/ Y position offsets.
  $DFF1,$02 Pixel/ control data.
  $DFF3,$01 Animation sequence terminator.
  $DFF4,$01 Animation sequence terminator.
N $DFF5 Sprite #N($13C), Frame #N$01 ($0C bytes).
  $DFF5,$02 X/ Y position offsets.
  $DFF7,$0A Pixel/ control data.
  $E001,$01 Frame #N$01 terminator.
  $E002,$01 Frame #N$02 terminator.
  $E003,$01 Frame #N$03 terminator.
N $E004 Sprite #N($13C), Frame #N$04 ($03 bytes).
  $E004,$02 X/ Y position offsets.
  $E006,$01 Pixel/ control data.
  $E007,$01 Animation sequence terminator.
N $E008 Sprite #N($13D), Frame #N$01 ($0D bytes).
  $E008,$02 X/ Y position offsets.
  $E00A,$0B Pixel/ control data.
  $E015,$01 Animation sequence terminator.
N $E016 Sprite #N($13E), Frame #N$01 (control byte).
  $E016,$01 Control data.
  $E017,$01 Animation sequence terminator.
  $E018,$01 Animation sequence terminator.
  $E019,$01 Animation sequence terminator.
  $E01A,$01 Animation sequence terminator.
  $E01B,$01 Animation sequence terminator.
  $E01C,$01 Frame #N$01 terminator.
  $E01D,$01 Frame #N$02 terminator.
N $E01E Sprite #N($143), Frame #N$03 ($19 bytes).
  $E01E,$02 X/ Y position offsets.
  $E020,$17 Pixel/ control data.
  $E037,$01 Frame #N$03 terminator.
  $E038,$01 Animation sequence terminator.
N $E039 Sprite #N($144), Frame #N$01.
  $E039,$02 X/ Y position offsets.
  $E03B,$08 Pixel data (2 character rows × 4 bytes each).
  $E043,$01 Frame #N$01 terminator.
  $E044,$01 Frame #N$02 terminator.
N $E045 Sprite #N($144), Frame #N$03 (position only).
  $E045,$02 X/ Y position offsets.
  $E047,$01 Animation sequence terminator.
N $E048 Sprite #N($145), Frame #N$01 ($16 bytes).
  $E048,$02 X/ Y position offsets.
  $E04A,$14 Pixel/ control data.
  $E05E,$01 Frame #N$01 terminator.
  $E05F,$01 Frame #N$02 terminator.
N $E060 Sprite #N($145), Frame #N$03.
  $E060,$02 X/ Y position offsets.
  $E062,$08 Pixel data (2 character rows × 4 bytes each).
  $E06A,$01 Animation sequence terminator.
N $E06B Sprite #N($146), Frame #N$01 ($0E bytes).
  $E06B,$02 X/ Y position offsets.
  $E06D,$0C Pixel/ control data.
  $E079,$01 Frame #N$01 terminator.
  $E07A,$01 Frame #N$02 terminator.
  $E07B,$01 Frame #N$03 terminator.
N $E07C Sprite #N($146), Frame #N$04 ($10 bytes).
  $E07C,$02 X/ Y position offsets.
  $E07E,$0E Pixel/ control data.
  $E08C,$01 Frame #N$04 terminator.
  $E08D,$01 Animation sequence terminator.
N $E08E Sprite #N($147), Frame #N$01 (control byte).
  $E08E,$01 Control data.
  $E08F,$01 Frame #N$01 terminator.
N $E090 Sprite #N($147), Frame #N$02 ($10 bytes).
  $E090,$02 X/ Y position offsets.
  $E092,$0E Pixel/ control data.
  $E0A0,$01 Frame #N$02 terminator.
  $E0A1,$01 Frame #N$03 terminator.
N $E0A2 Sprite #N($147), Frame #N$04 ($19 bytes).
  $E0A2,$02 X/ Y position offsets.
  $E0A4,$17 Pixel/ control data.
  $E0BB,$01 Frame #N$04 terminator.
  $E0BC,$01 Frame #N$05 terminator.
N $E0BD Sprite #N($147), Frame #N$06 ($19 bytes).
  $E0BD,$02 X/ Y position offsets.
  $E0BF,$17 Pixel/ control data.
  $E0D6,$01 Frame #N$06 terminator.
  $E0D7,$01 Animation sequence terminator.
N $E0D8 Sprite #N($148), Frame #N$01.
  $E0D8,$02 X/ Y position offsets.
  $E0DA,$08 Pixel data (2 character rows × 4 bytes each).
  $E0E2,$01 Frame #N$01 terminator.
  $E0E3,$01 Frame #N$02 terminator.
N $E0E4 Sprite #N($148), Frame #N$03 ($09 bytes).
  $E0E4,$02 X/ Y position offsets.
  $E0E6,$07 Pixel/ control data.
  $E0ED,$01 Frame #N$03 terminator.
  $E0EE,$01 Frame #N$04 terminator.
  $E0EF,$01 Frame #N$05 terminator.
N $E0F0 Sprite #N($148), Frame #N$06 ($10 bytes).
  $E0F0,$02 X/ Y position offsets.
  $E0F2,$0E Pixel/ control data.
  $E100,$01 Frame #N$06 terminator.
  $E101,$01 Frame #N$07 terminator.
N $E102 Sprite #N($148), Frame #N$08.
  $E102,$02 X/ Y position offsets.
  $E104,$08 Pixel data (2 character rows × 4 bytes each).
  $E10C,$01 Animation sequence terminator.
N $E10D Sprite #N($149), Frame #N$01 ($0E bytes).
  $E10D,$02 X/ Y position offsets.
  $E10F,$0C Pixel/ control data.
  $E11B,$01 Frame #N$01 terminator.
  $E11C,$01 Frame #N$02 terminator.
N $E11D Sprite #N($149), Frame #N$03 ($19 bytes).
  $E11D,$02 X/ Y position offsets.
  $E11F,$17 Pixel/ control data.
  $E136,$01 Frame #N$03 terminator.
  $E137,$01 Animation sequence terminator.
N $E138 Sprite #N($14A), Frame #N$01.
  $E138,$02 X/ Y position offsets.
  $E13A,$08 Pixel data (2 character rows × 4 bytes each).
  $E142,$01 Frame #N$01 terminator.
  $E143,$01 Frame #N$02 terminator.
N $E144 Sprite #N($14A), Frame #N$03 ($09 bytes).
  $E144,$02 X/ Y position offsets.
  $E146,$07 Pixel/ control data.
  $E14D,$01 Frame #N$03 terminator.
  $E14E,$01 Frame #N$04 terminator.
N $E14F Sprite #N($14A), Frame #N$05 ($08 bytes).
  $E14F,$02 X/ Y position offsets.
  $E151,$06 Pixel/ control data.
  $E157,$01 Animation sequence terminator.
N $E158 Sprite #N($14B), Frame #N$01 ($10 bytes).
  $E158,$02 X/ Y position offsets.
  $E15A,$0E Pixel/ control data.
  $E168,$01 Frame #N$01 terminator.
  $E169,$01 Frame #N$02 terminator.
N $E16A Sprite #N($14B), Frame #N$03 ($0D bytes).
  $E16A,$02 X/ Y position offsets.
  $E16C,$0B Pixel/ control data.
  $E177,$01 Animation sequence terminator.
  $E178,$01 Animation sequence terminator.
  $E179,$01 Animation sequence terminator.
N $E17A Sprite #N($14E), Frame #N$01 ($09 bytes).
  $E17A,$02 X/ Y position offsets.
  $E17C,$07 Pixel/ control data.
  $E183,$01 Frame #N$01 terminator.
  $E184,$01 Frame #N$02 terminator.
  $E185,$01 Frame #N$03 terminator.
N $E186 Sprite #N($14E), Frame #N$04 ($10 bytes).
  $E186,$02 X/ Y position offsets.
  $E188,$0E Pixel/ control data.
  $E196,$01 Frame #N$04 terminator.
  $E197,$01 Animation sequence terminator.
N $E198 Sprite #N($14F), Frame #N$01.
  $E198,$02 X/ Y position offsets.
  $E19A,$08 Pixel data (2 character rows × 4 bytes each).
  $E1A2,$01 Frame #N$01 terminator.
  $E1A3,$01 Frame #N$02 terminator.
N $E1A4 Sprite #N($14F), Frame #N$03 ($09 bytes).
  $E1A4,$02 X/ Y position offsets.
  $E1A6,$07 Pixel/ control data.
  $E1AD,$01 Frame #N$03 terminator.
  $E1AE,$01 Frame #N$04 terminator.
N $E1AF Sprite #N($14F), Frame #N$05 ($19 bytes).
  $E1AF,$02 X/ Y position offsets.
  $E1B1,$17 Pixel/ control data.
  $E1C8,$01 Frame #N$05 terminator.
  $E1C9,$01 Frame #N$06 terminator.
  $E1CA,$01 Frame #N$07 terminator.
N $E1CB Sprite #N($14F), Frame #N$08 ($10 bytes).
  $E1CB,$02 X/ Y position offsets.
  $E1CD,$0E Pixel/ control data.
  $E1DB,$01 Frame #N$08 terminator.
  $E1DC,$01 Animation sequence terminator.
N $E1DD Sprite #N($150), Frame #N$01 (control byte).
  $E1DD,$01 Control data.
  $E1DE,$01 Frame #N$01 terminator.
N $E1DF Sprite #N($150), Frame #N$02 ($10 bytes).
  $E1DF,$02 X/ Y position offsets.
  $E1E1,$0E Pixel/ control data.
  $E1EF,$01 Frame #N$02 terminator.
  $E1F0,$01 Frame #N$03 terminator.
N $E1F1 Sprite #N($150), Frame #N$04 ($19 bytes).
  $E1F1,$02 X/ Y position offsets.
  $E1F3,$17 Pixel/ control data.
  $E20A,$01 Frame #N$04 terminator.
  $E20B,$01 Frame #N$05 terminator.
  $E20C,$01 Frame #N$06 terminator.
N $E20D Sprite #N($150), Frame #N$07 ($10 bytes).
  $E20D,$02 X/ Y position offsets.
  $E20F,$0E Pixel/ control data.
  $E21D,$01 Frame #N$07 terminator.
  $E21E,$01 Frame #N$08 terminator.
N $E21F Sprite #N($150), Frame #N$09 ($09 bytes).
  $E21F,$02 X/ Y position offsets.
  $E221,$07 Pixel/ control data.
  $E228,$01 Frame #N$09 terminator.
  $E229,$01 Animation sequence terminator.
  $E22A,$01 Frame #N$01 terminator.
  $E22B,$01 Frame #N$02 terminator.
N $E22C Sprite #N($151), Frame #N$03 ($03 bytes).
  $E22C,$02 X/ Y position offsets.
  $E22E,$01 Pixel/ control data.
  $E22F,$01 Animation sequence terminator.
N $E230 Sprite #N($152), Frame #N$01 ($0C bytes).
  $E230,$02 X/ Y position offsets.
  $E232,$0A Pixel/ control data.
  $E23C,$01 Frame #N$01 terminator.
  $E23D,$01 Frame #N$02 terminator.
  $E23E,$01 Frame #N$03 terminator.
N $E23F Sprite #N($152), Frame #N$04 ($10 bytes).
  $E23F,$02 X/ Y position offsets.
  $E241,$0E Pixel/ control data.
  $E24F,$01 Frame #N$04 terminator.
  $E250,$01 Animation sequence terminator.
N $E251 Sprite #N($153), Frame #N$01 (control byte).
  $E251,$01 Control data.
  $E252,$01 Frame #N$01 terminator.
N $E253 Sprite #N($153), Frame #N$02 ($10 bytes).
  $E253,$02 X/ Y position offsets.
  $E255,$0E Pixel/ control data.
  $E263,$01 Frame #N$02 terminator.
  $E264,$01 Animation sequence terminator.
  $E265,$01 Frame #N$01 terminator.
  $E266,$01 Frame #N$02 terminator.
N $E267 Sprite #N($154), Frame #N$03 (control byte).
  $E267,$01 Control data.
  $E268,$01 Animation sequence terminator.
N $E269 Sprite #N($155), Frame #N$01 (position only).
  $E269,$02 X/ Y position offsets.
  $E26B,$01 Animation sequence terminator.
N $E26C Sprite #N($156), Frame #N$01 ($06 bytes).
  $E26C,$02 X/ Y position offsets.
  $E26E,$04 Pixel/ control data.
  $E272,$01 Animation sequence terminator.
  $E273,$01 Animation sequence terminator.
N $E274 Sprite #N($158), Frame #N$01 ($03 bytes).
  $E274,$02 X/ Y position offsets.
  $E276,$01 Pixel/ control data.
  $E277,$01 Frame #N$01 terminator.
  $E278,$01 Frame #N$02 terminator.
  $E279,$01 Frame #N$03 terminator.
N $E27A Sprite #N($158), Frame #N$04 ($10 bytes).
  $E27A,$02 X/ Y position offsets.
  $E27C,$0E Pixel/ control data.
  $E28A,$01 Frame #N$04 terminator.
  $E28B,$01 Animation sequence terminator.
  $E28C,$01 Frame #N$01 terminator.
  $E28D,$01 Frame #N$02 terminator.
N $E28E Sprite #N($159), Frame #N$03 ($0E bytes).
  $E28E,$02 X/ Y position offsets.
  $E290,$0C Pixel/ control data.
  $E29C,$01 Animation sequence terminator.
N $E29D Sprite #N($15A), Frame #N$01 (control byte).
  $E29D,$01 Control data.
  $E29E,$01 Frame #N$01 terminator.
  $E29F,$01 Frame #N$02 terminator.
  $E2A0,$01 Frame #N$03 terminator.
N $E2A1 Sprite #N($15A), Frame #N$04 ($10 bytes).
  $E2A1,$02 X/ Y position offsets.
  $E2A3,$0E Pixel/ control data.
  $E2B1,$01 Frame #N$04 terminator.
  $E2B2,$01 Animation sequence terminator.
N $E2B3 Sprite #N($15B), Frame #N$01 (control byte).
  $E2B3,$01 Control data.
  $E2B4,$01 Frame #N$01 terminator.
N $E2B5 Sprite #N($15B), Frame #N$02 ($06 bytes).
  $E2B5,$02 X/ Y position offsets.
  $E2B7,$04 Pixel/ control data.
  $E2BB,$01 Animation sequence terminator.
  $E2BC,$01 Animation sequence terminator.
  $E2BD,$01 Frame #N$01 terminator.
  $E2BE,$01 Frame #N$02 terminator.
N $E2BF Sprite #N($15D), Frame #N$03 ($0F bytes).
  $E2BF,$02 X/ Y position offsets.
  $E2C1,$0D Pixel/ control data.
  $E2CE,$01 Animation sequence terminator.
N $E2CF Sprite #N($15E), Frame #N$01 (control byte).
  $E2CF,$01 Control data.
  $E2D0,$01 Frame #N$01 terminator.
  $E2D1,$01 Frame #N$02 terminator.
  $E2D2,$01 Frame #N$03 terminator.
N $E2D3 Sprite #N($15E), Frame #N$04 ($10 bytes).
  $E2D3,$02 X/ Y position offsets.
  $E2D5,$0E Pixel/ control data.
  $E2E3,$01 Frame #N$04 terminator.
  $E2E4,$01 Animation sequence terminator.
N $E2E5 Sprite #N($15F), Frame #N$01.
  $E2E5,$02 X/ Y position offsets.
  $E2E7,$08 Pixel data (2 character rows × 4 bytes each).
  $E2EF,$01 Frame #N$01 terminator.
  $E2F0,$01 Frame #N$02 terminator.
  $E2F1,$01 Frame #N$03 terminator.
N $E2F2 Sprite #N($15F), Frame #N$04 ($10 bytes).
  $E2F2,$02 X/ Y position offsets.
  $E2F4,$0E Pixel/ control data.
  $E302,$01 Frame #N$04 terminator.
  $E303,$01 Frame #N$05 terminator.
  $E304,$01 Frame #N$06 terminator.
N $E305 Sprite #N($15F), Frame #N$07 ($10 bytes).
  $E305,$02 X/ Y position offsets.
  $E307,$0E Pixel/ control data.
  $E315,$01 Frame #N$07 terminator.
  $E316,$01 Animation sequence terminator.
N $E317 Sprite #N($160), Frame #N$01 ($04 bytes).
  $E317,$02 X/ Y position offsets.
  $E319,$02 Pixel/ control data.
  $E31B,$01 Animation sequence terminator.
N $E31C Sprite #N($161), Frame #N$01 (position only).
  $E31C,$02 X/ Y position offsets.
  $E31E,$01 Animation sequence terminator.
N $E31F Sprite #N($162), Frame #N$01 (position only).
  $E31F,$02 X/ Y position offsets.
  $E321,$01 Frame #N$01 terminator.
  $E322,$01 Frame #N$02 terminator.
N $E323 Sprite #N($162), Frame #N$03 ($09 bytes).
  $E323,$02 X/ Y position offsets.
  $E325,$07 Pixel/ control data.
  $E32C,$01 Frame #N$03 terminator.
  $E32D,$01 Frame #N$04 terminator.
  $E32E,$01 Frame #N$05 terminator.
N $E32F Sprite #N($162), Frame #N$06 ($10 bytes).
  $E32F,$02 X/ Y position offsets.
  $E331,$0E Pixel/ control data.
  $E33F,$01 Frame #N$06 terminator.
  $E340,$01 Frame #N$07 terminator.
  $E341,$01 Frame #N$08 terminator.
N $E342 Sprite #N($162), Frame #N$09 ($10 bytes).
  $E342,$02 X/ Y position offsets.
  $E344,$0E Pixel/ control data.
  $E352,$01 Frame #N$09 terminator.
  $E353,$01 Animation sequence terminator.
N $E354 Sprite #N($163), Frame #N$01.
  $E354,$02 X/ Y position offsets.
  $E356,$08 Pixel data (2 character rows × 4 bytes each).
  $E35E,$01 Frame #N$01 terminator.
  $E35F,$01 Frame #N$02 terminator.
  $E360,$01 Frame #N$03 terminator.
N $E361 Sprite #N($163), Frame #N$04 ($10 bytes).
  $E361,$02 X/ Y position offsets.
  $E363,$0E Pixel/ control data.
  $E371,$01 Frame #N$04 terminator.
  $E372,$01 Animation sequence terminator.
N $E373 Sprite #N($164), Frame #N$01 (control byte).
  $E373,$01 Control data.
  $E374,$01 Frame #N$01 terminator.
N $E375 Sprite #N($164), Frame #N$02 ($07 bytes).
  $E375,$02 X/ Y position offsets.
  $E377,$05 Pixel/ control data.
  $E37C,$01 Animation sequence terminator.
N $E37D Sprite #N($165), Frame #N$01 ($08 bytes).
  $E37D,$02 X/ Y position offsets.
  $E37F,$06 Pixel/ control data.
  $E385,$01 Frame #N$01 terminator.
  $E386,$01 Frame #N$02 terminator.
  $E387,$01 Frame #N$03 terminator.
N $E388 Sprite #N($165), Frame #N$04 ($10 bytes).
  $E388,$02 X/ Y position offsets.
  $E38A,$0E Pixel/ control data.
  $E398,$01 Frame #N$04 terminator.
  $E399,$01 Animation sequence terminator.
N $E39A Sprite #N($166), Frame #N$01.
  $E39A,$02 X/ Y position offsets.
  $E39C,$08 Pixel data (2 character rows × 4 bytes each).
  $E3A4,$01 Frame #N$01 terminator.
  $E3A5,$01 Frame #N$02 terminator.
  $E3A6,$01 Frame #N$03 terminator.
N $E3A7 Sprite #N($166), Frame #N$04 ($10 bytes).
  $E3A7,$02 X/ Y position offsets.
  $E3A9,$0E Pixel/ control data.
  $E3B7,$01 Frame #N$04 terminator.
  $E3B8,$01 Animation sequence terminator.
N $E3B9 Sprite #N($167), Frame #N$01 (control byte).
  $E3B9,$01 Control data.
  $E3BA,$01 Frame #N$01 terminator.
N $E3BB Sprite #N($167), Frame #N$02 ($03 bytes).
  $E3BB,$02 X/ Y position offsets.
  $E3BD,$01 Pixel/ control data.
  $E3BE,$01 Animation sequence terminator.
N $E3BF Sprite #N($168), Frame #N$01 ($0C bytes).
  $E3BF,$02 X/ Y position offsets.
  $E3C1,$0A Pixel/ control data.
  $E3CB,$01 Frame #N$01 terminator.
  $E3CC,$01 Frame #N$02 terminator.
  $E3CD,$01 Frame #N$03 terminator.
N $E3CE Sprite #N($168), Frame #N$04 ($10 bytes).
  $E3CE,$02 X/ Y position offsets.
  $E3D0,$0E Pixel/ control data.
  $E3DE,$01 Frame #N$04 terminator.
  $E3DF,$01 Animation sequence terminator.
N $E3E0 Sprite #N($169), Frame #N$01.
  $E3E0,$02 X/ Y position offsets.
  $E3E2,$08 Pixel data (2 character rows × 4 bytes each).
  $E3EA,$01 Frame #N$01 terminator.
  $E3EB,$01 Frame #N$02 terminator.
N $E3EC Sprite #N($169), Frame #N$03 ($09 bytes).
  $E3EC,$02 X/ Y position offsets.
  $E3EE,$07 Pixel/ control data.
  $E3F5,$01 Frame #N$03 terminator.
  $E3F6,$01 Animation sequence terminator.
N $E3F7 Sprite #N($16A), Frame #N$01 ($05 bytes).
  $E3F7,$02 X/ Y position offsets.
  $E3F9,$03 Pixel/ control data.
  $E3FC,$01 Animation sequence terminator.
  $E3FD,$01 Animation sequence terminator.
  $E3FE,$01 Animation sequence terminator.
N $E3FF Sprite #N($16D), Frame #N$01 (position only).
  $E3FF,$02 X/ Y position offsets.
  $E401,$01 Frame #N$01 terminator.
  $E402,$01 Frame #N$02 terminator.
N $E403 Sprite #N($16D), Frame #N$03 ($09 bytes).
  $E403,$02 X/ Y position offsets.
  $E405,$07 Pixel/ control data.
  $E40C,$01 Frame #N$03 terminator.
  $E40D,$01 Animation sequence terminator.
N $E40E Sprite #N($16E), Frame #N$01 ($12 bytes).
  $E40E,$02 X/ Y position offsets.
  $E410,$10 Pixel/ control data.
  $E420,$01 Frame #N$01 terminator.
  $E421,$01 Frame #N$02 terminator.
  $E422,$01 Frame #N$03 terminator.
N $E423 Sprite #N($16E), Frame #N$04 ($10 bytes).
  $E423,$02 X/ Y position offsets.
  $E425,$0E Pixel/ control data.
  $E433,$01 Frame #N$04 terminator.
  $E434,$01 Animation sequence terminator.
N $E435 Sprite #N($16F), Frame #N$01 ($09 bytes).
  $E435,$02 X/ Y position offsets.
  $E437,$07 Pixel/ control data.
  $E43E,$01 Animation sequence terminator.
  $E43F,$01 Animation sequence terminator.
  $E440,$01 Animation sequence terminator.
N $E441 Sprite #N($172), Frame #N$01 ($06 bytes).
  $E441,$02 X/ Y position offsets.
  $E443,$04 Pixel/ control data.
  $E447,$01 Frame #N$01 terminator.
  $E448,$01 Frame #N$02 terminator.
  $E449,$01 Frame #N$03 terminator.
N $E44A Sprite #N($172), Frame #N$04 ($10 bytes).
  $E44A,$02 X/ Y position offsets.
  $E44C,$0E Pixel/ control data.
  $E45A,$01 Frame #N$04 terminator.
  $E45B,$01 Animation sequence terminator.
N $E45C Sprite #N($173), Frame #N$01 ($05 bytes).
  $E45C,$02 X/ Y position offsets.
  $E45E,$03 Pixel/ control data.
  $E461,$01 Animation sequence terminator.
N $E462 Sprite #N($174), Frame #N$01 ($04 bytes).
  $E462,$02 X/ Y position offsets.
  $E464,$02 Pixel/ control data.
  $E466,$01 Frame #N$01 terminator.
  $E467,$01 Frame #N$02 terminator.
  $E468,$01 Frame #N$03 terminator.
N $E469 Sprite #N($174), Frame #N$04 ($0F bytes).
  $E469,$02 X/ Y position offsets.
  $E46B,$0D Pixel/ control data.
  $E478,$01 Frame #N$04 terminator.
  $E479,$01 Frame #N$05 terminator.
  $E47A,$01 Frame #N$06 terminator.
  $E47B,$01 Frame #N$07 terminator.
N $E47C Sprite #N($174), Frame #N$08 ($0C bytes).
  $E47C,$02 X/ Y position offsets.
  $E47E,$0A Pixel/ control data.
  $E488,$01 Animation sequence terminator.
N $E489 Sprite #N($175), Frame #N$01 (control byte).
  $E489,$01 Control data.
  $E48A,$01 Animation sequence terminator.
N $E48B Sprite #N($176), Frame #N$01 (control byte).
  $E48B,$01 Control data.
  $E48C,$01 Frame #N$01 terminator.
  $E48D,$01 Animation sequence terminator.
N $E48E Sprite #N($177), Frame #N$01 (control byte).
  $E48E,$01 Control data.
  $E48F,$01 Frame #N$01 terminator.
N $E490 Sprite #N($177), Frame #N$02 ($05 bytes).
  $E490,$02 X/ Y position offsets.
  $E492,$03 Pixel/ control data.
  $E495,$01 Animation sequence terminator.
N $E496 Sprite #N($178), Frame #N$01.
  $E496,$02 X/ Y position offsets.
  $E498,$08 Pixel data (2 character rows × 4 bytes each).
  $E4A0,$01 Frame #N$01 terminator.
  $E4A1,$01 Frame #N$02 terminator.
  $E4A2,$01 Frame #N$03 terminator.
N $E4A3 Sprite #N($178), Frame #N$04 ($0F bytes).
  $E4A3,$02 X/ Y position offsets.
  $E4A5,$0D Pixel/ control data.
  $E4B2,$01 Frame #N$04 terminator.
  $E4B3,$01 Frame #N$05 terminator.
  $E4B4,$01 Frame #N$06 terminator.
  $E4B5,$01 Frame #N$07 terminator.
N $E4B6 Sprite #N($178), Frame #N$08 ($10 bytes).
  $E4B6,$02 X/ Y position offsets.
  $E4B8,$0E Pixel/ control data.
  $E4C6,$01 Frame #N$08 terminator.
  $E4C7,$01 Animation sequence terminator.
N $E4C8 Sprite #N($179), Frame #N$01 (control byte).
  $E4C8,$01 Control data.
  $E4C9,$01 Frame #N$01 terminator.
N $E4CA Sprite #N($179), Frame #N$02 ($07 bytes).
  $E4CA,$02 X/ Y position offsets.
  $E4CC,$05 Pixel/ control data.
  $E4D1,$01 Animation sequence terminator.
N $E4D2 Sprite #N($17A), Frame #N$01 ($08 bytes).
  $E4D2,$02 X/ Y position offsets.
  $E4D4,$06 Pixel/ control data.
  $E4DA,$01 Frame #N$01 terminator.
  $E4DB,$01 Frame #N$02 terminator.
  $E4DC,$01 Frame #N$03 terminator.
N $E4DD Sprite #N($17A), Frame #N$04 ($0B bytes).
  $E4DD,$02 X/ Y position offsets.
  $E4DF,$09 Pixel/ control data.
  $E4E8,$01 Frame #N$04 terminator.
N $E4E9 Sprite #N($17A), Frame #N$05 ($04 bytes).
  $E4E9,$02 X/ Y position offsets.
  $E4EB,$02 Pixel/ control data.
  $E4ED,$01 Frame #N$05 terminator.
  $E4EE,$01 Frame #N$06 terminator.
  $E4EF,$01 Frame #N$07 terminator.
N $E4F0 Sprite #N($17A), Frame #N$08 ($08 bytes).
  $E4F0,$02 X/ Y position offsets.
  $E4F2,$06 Pixel/ control data.
  $E4F8,$01 Animation sequence terminator.
N $E4F9 Sprite #N($17B), Frame #N$01 (control byte).
  $E4F9,$01 Control data.
  $E4FA,$01 Animation sequence terminator.
N $E4FB Sprite #N($17C), Frame #N$01 ($05 bytes).
  $E4FB,$02 X/ Y position offsets.
  $E4FD,$03 Pixel/ control data.
  $E500,$01 Frame #N$01 terminator.
  $E501,$01 Animation sequence terminator.
N $E502 Sprite #N($17D), Frame #N$01 (control byte).
  $E502,$01 Control data.
  $E503,$01 Frame #N$01 terminator.
N $E504 Sprite #N($17D), Frame #N$02 (control byte).
  $E504,$01 Control data.
  $E505,$01 Animation sequence terminator.
N $E506 Sprite #N($17E), Frame #N$01 ($0E bytes).
  $E506,$02 X/ Y position offsets.
  $E508,$0C Pixel/ control data.
  $E514,$01 Frame #N$01 terminator.
  $E515,$01 Frame #N$02 terminator.
  $E516,$01 Frame #N$03 terminator.
N $E517 Sprite #N($17E), Frame #N$04 ($0B bytes).
  $E517,$02 X/ Y position offsets.
  $E519,$09 Pixel/ control data.
  $E522,$01 Frame #N$04 terminator.
N $E523 Sprite #N($17E), Frame #N$05 ($04 bytes).
  $E523,$02 X/ Y position offsets.
  $E525,$02 Pixel/ control data.
  $E527,$01 Frame #N$05 terminator.
  $E528,$01 Frame #N$06 terminator.
  $E529,$01 Frame #N$07 terminator.
N $E52A Sprite #N($17E), Frame #N$08 ($10 bytes).
  $E52A,$02 X/ Y position offsets.
  $E52C,$0E Pixel/ control data.
  $E53A,$01 Frame #N$08 terminator.
  $E53B,$01 Animation sequence terminator.
  $E53C,$C4,$08

b $E600 Table: Level Objects
@ $E600 label=Table_LevelObjects
D $E600 The objects for each level. #R$7200 copies these to #R$FA00 for every
. section of the level, and then picks where each one goes at random. There are
. #N$08 objects per level, and each one is #N$08 bytes.
. #TABLE(default,centre,centre)
. { =h Byte | =h Meaning }
. { #N$01 | Bit 7: not used or removed, bit 6: moving left,
. bit 5: moving right, bits 0-3: how slowly it moves }
. { #N$02 | Counts down to the next move }
. { #N$03 | Animation frame, which counts down from #N$0E }
. { #N$04 | Position within the terrain section (#N$00-#N$07) }
. { #N$05 | Low byte of the pointer into #R$BB00 }
. { #N$06 | Bit 7: facing left, bits 5-6: type, bit 4: half a row higher,
. bits 0-3: screen row }
. { #N$07-#N$08 | Position in #R$9E00 }
. TABLE#
N $E600 The type sets the colour, which decides what happens when the player
. hits it (see #R$76D7).
. #TABLE(default,centre,centre)
. { =h Type | =h Colour }
. { #N$00 | #COLOUR$43 }
. { #N$01 | #COLOUR$45 }
. { #N$02 | #COLOUR$42 }
. { #N$03 | #COLOUR$46 }
. TABLE#
N $E600 Level 1.
  $E600,$08 #IF(#PEEK(#PC)&$80)(Not used,Type #N(#PEEK(#PC+$05)/$20&$03)).
L $E600,$08,$08,$02
N $E640 Level 2.
@ $E640 label=Table_LevelObjects_LevelTwo
  $E640,$08 #IF(#PEEK(#PC)&$80)(Not used,Type #N(#PEEK(#PC+$05)/$20&$03)).
L $E640,$08,$08,$02
N $E680 Level 3.
@ $E680 label=Table_LevelObjects_LevelThree
  $E680,$08 #IF(#PEEK(#PC)&$80)(Not used,Type #N(#PEEK(#PC+$05)/$20&$03)).
L $E680,$08,$08,$02
N $E6C0 Level 4.
@ $E6C0 label=Table_LevelObjects_LevelFour
  $E6C0,$08 #IF(#PEEK(#PC)&$80)(Not used,Type #N(#PEEK(#PC+$05)/$20&$03)).
L $E6C0,$08,$08,$02
N $E700 Level 5.
@ $E700 label=Table_LevelObjects_LevelFive
  $E700,$08 #IF(#PEEK(#PC)&$80)(Not used,Type #N(#PEEK(#PC+$05)/$20&$03)).
L $E700,$08,$08,$02
N $E740 Level 6.
@ $E740 label=Table_LevelObjects_LevelSix
  $E740,$08 #IF(#PEEK(#PC)&$80)(Not used,Type #N(#PEEK(#PC+$05)/$20&$03)).
L $E740,$08,$08,$02
N $E780 Level 7.
@ $E780 label=Table_LevelObjects_LevelSeven
  $E780,$08 #IF(#PEEK(#PC)&$80)(Not used,Type #N(#PEEK(#PC+$05)/$20&$03)).
L $E780,$08,$08,$02
N $E7C0 Level 8.
@ $E7C0 label=Table_LevelObjects_LevelEight
  $E7C0,$08 #IF(#PEEK(#PC)&$80)(Not used,Type #N(#PEEK(#PC+$05)/$20&$03)).
L $E7C0,$08,$08,$02

c $E800 Initialise Demo Mode
@ $E800 label=InitialiseDemoMode
  $E800,$06 Write #R$73B7 to *#R$782C.
  $E806,$05 Write #N$05 to *#R$7820.
  $E80B,$03 Jump to #R$6CAA.

c $E80E Initialise Game
@ $E80E label=InitialiseGame
  $E80E,$04 Set #REGsp to #N$FFFF.
  $E812,$03 Call #R$6414.
  $E815,$06 Write #R$6828 to #R$7850.
N $E81B The game comes back to here when it's over, and after the instructions
. and controls pages.
@ $E81B label=StartScreen
  $E81B,$06 Write *#R$7850 to *#R$782C.
  $E821,$03 Call #R$749C.
  $E824,$03 Call #R$E8E4.
  $E827,$05 Write #N$FF to *#R$7820. #R$7200 adds one to this before the game
. starts.
  $E82C,$03 Call #R$E891.
N $E82F Wait for keyboard input.
@ $E82F label=StartScreen_Input
  $E82F,$03 Call #R$6828.
  $E832,$03 Jump to #R$E82F until any key is pressed.
N $E835 Should we start the demo mode?
  $E835,$05 Call #R$E800 if a key from the top row has been pressed.
N $E83A Should we display the instructions?
  $E83A,$04 Jump to #R$E843 if a key from the second row has not been pressed.
  $E83E,$03 Call #R$ED52.
  $E841,$02 Jump to #R$E81B.
N $E843 Should we start a new game?
@ $E843 label=TestStartGame
  $E843,$05 Jump to #R$ECAB if a key from the third row has not been pressed.
N $E848 Else a key from the third row was pressed so handle changing the
. controls.
  $E848,$03 Call #R$EB43.
  $E84B,$02 Jump to #R$E81B.

c $E84D Handler: Freeze
@ $E84D label=Handler_Freeze
D $E84D Stops all of the objects from moving for a short while, at the cost of
. some fuel. It does this by dropping the return address, so that #R$72C3
. finishes early.
R $E84D HL Objects pointer
  $E84D,$03 Write the objects pointer to *#R$783E.
  $E850,$03 Fetch *#R$7852.
  $E853,$03 Jump to #R$E85C if the objects aren't frozen.
  $E856,$04 Decrease *#R$7852 by one.
  $E85A,$01 Drop the return address from the stack.
  $E85B,$01 Return.
N $E85C The objects aren't frozen, so check if the player wants to freeze them.
@ $E85C label=Handler_Freeze_TestInput
  $E85C,$06 Return if freeze isn't being pressed (bit 4 of *#R$7828 is zero).
  $E862,$05 Write #N$4B to *#R$7852.
N $E867 This costs the player #N$0800 of their fuel, by taking #N$08 off the
. high byte.
  $E867,$03 Fetch the high byte of the fuel from *#R$783C(#N$783D).
  $E86A,$02 Subtract #N$08.
N $E86C See #POKE(infinite_fuel,Infinite Fuel).
  $E86C,$03 Write the high byte of the fuel back to *#R$783C(#N$783D).
  $E86F,$01 Drop the return address from the stack.
  $E870,$01 Return.

t $E871 Messaging: Welcome
@ $E871 label=Messaging_Welcome
  $E871,$20 "#STR(#PC,$04,$20)".

c $E891 Display Start Screen
@ $E891 label=DisplayStartScreen
D $E891 Draws the start screen.
N $E891 #UDGTABLE(default,centre) { #PUSHS #SIM(start=$E821,stop=$E8DD) #SCR$02(start-screen) #POPS } UDGTABLE#
N $E891 Colour the top two rows of the screen with #COLOUR$1F.
  $E891,$03 Point #REGhl at #N$5800 (attribute buffer).
  $E894,$02 Set a counter in #REGb for #N$40 attributes.
@ $E896 label=HeaderAttributes_Loop
  $E896,$02 Write #COLOUR$1F to the attribute buffer.
  $E898,$01 Move on to the next attribute.
  $E899,$02 Decrease the attribute counter by one and loop back to #R$E896 until
. both rows are done.
N $E89B Colour the rest of the rows down to the footer with #COLOUR$06.
  $E89B,$03 Point #REGde at the attribute after the one in #REGhl.
  $E89E,$03 Set a counter in #REGbc for #N$01BF attributes.
  $E8A1,$02 Write #COLOUR$06 to #N$5840 (attribute buffer).
  $E8A3,$02 Copy this to all the rows above the footer, which starts at #N$5A00
. (attribute buffer).
N $E8A5 Print the "#STR($E871,$04,$20)" messaging.
  $E8A5,$01 Switch to the shadow registers.
  $E8A6,$03 Point #REGde' at #N$4000 (screen buffer).
  $E8A9,$01 Switch back to the normal registers.
  $E8AA,$03 Point #REGhl at #R$E871.
  $E8AD,$02 Set a counter in #REGb for #N$20 characters.
  $E8AF,$03 Call #R$74D3.
N $E8B2 This section of the routine handles the cute row of bike graphics in the
. top of the display. The screen position has already moved on to the second
. row.
  $E8B2,$02 Set a counter in #REGb for #N$10 bikes.
@ $E8B4 label=HeaderBike_Loop
  $E8B4,$01 Switch to the shadow registers.
  $E8B5,$02 Point #REGhl' at #R$789C. #R$74AA sets the high byte.
N $E8B7 Print the left side of the bike graphic. #R$74AA always switches back to
. the normal registers when it finishes.
  $E8B7,$03 Call #R$74AA.
  $E8BA,$01 Switch to the shadow registers again.
N $E8BB Print the right side of the bike graphic, which follows the left side in
. memory.
  $E8BB,$03 Call #R$74AA.
  $E8BE,$02 Decrease the bike counter by one and loop back to #R$E8B4 until the
. whole row is done.
N $E8C0 The start screen messaging at #R$A800 is split into #N$04 blocks of text
. #N$40 characters long.
  $E8C0,$02 Set a counter in #REGc for #N$04 blocks of text.
  $E8C2,$01 Switch to the shadow registers.
  $E8C3,$03 Point #REGde' at #N$4060 (screen buffer).
  $E8C6,$01 Switch back to the normal registers.
  $E8C7,$03 Point #REGhl at #R$A800.
N $E8CA #R$EB43 also uses the code from here, to print its own blocks of text.
@ $E8CA label=StartScreen_TextLoop
  $E8CA,$02 Set a counter in #REGb for #N$40 characters.
  $E8CC,$03 Call #R$74D3.
  $E8CF,$01 Switch to the shadow registers.
  $E8D0,$04 Jump to #R$E8D6 if this is still the same third of the screen.
  $E8D4,$02 Move to the middle third of the screen, #N$48.
N $E8D6 Leave a blank row between the blocks of text.
@ $E8D6 label=StartScreen_SkipRow
  $E8D6,$03 Add #N$20 to the low byte of the screen position.
  $E8D9,$01 Switch back to the normal registers.
  $E8DA,$03 Jump back to #R$E8CA until all of the blocks have been printed.
  $E8DD,$03 Jump to #R$EBE6.

u $E8E0

c $E8E4 Display Pink Footer
@ $E8E4 label=DisplayPinkFooter
D $E8E4 Draws the footer of the start screen in the bottom third of the screen,
. using #R$A900.
  $E8E4,$03 Point #REGde at #N$5000 (screen buffer).
  $E8E7,$03 Point #REGhl at #R$A900.
  $E8EA,$03 Set a counter in #REGbc of #N($0800,$04,$04) bytes.
  $E8ED,$02 Copy the pixels to the screen buffer.
N $E8EF The attributes follow on from the pixels, so #REGhl already points to
. them.
  $E8EF,$02 Point #REGde at #N$5A00 (attribute buffer).
  $E8F1,$02 Set a counter in #REGbc of #N($0100,$04,$04) bytes.
  $E8F3,$02 Copy the attributes to the attribute buffer.
  $E8F5,$01 Return.

c $E8F6 Get Kempston Joystick Input
@ $E8F6 label=KempstonJoystickInput
D $E8F6 The input method for a Kempston Joystick, which #R$6B48 jumps to.
  $E8F6,$02 Read Kempston Joystick input.
  $E8F8,$01 Return.

u $E8F9

t $E900 Messaging: Control Selection
@ $E900 label=Messaging_ControlSelection
  $E900,$A0,$20 Wheelie control selection page.
@ $E9A0 label=Messaging_Blank
  $E9A0,$40,$20 Empty blanking space.
  $E9E0,$20 "#STR(#PC,$04,$20)".
@ $EA00 label=Messaging_ChangeControls
  $EA00,$20 Change controls for (#R$EA60, #R$EA80, #R$EAA0, #R$EAC0, #R$EAE0).
@ $EA20 label=Messaging_Warning
  $EA20,$40,$20 Warning message.
@ $EA60 label=Messaging_Left
  $EA60,$20 "#STR(#PC,$04,$20)".
@ $EA80 label=Messaging_Right
  $EA80,$20 "#STR(#PC,$04,$20)".
@ $EAA0 label=Messaging_Up
  $EAA0,$20 "#STR(#PC,$04,$20)".
@ $EAC0 label=Messaging_Down
  $EAC0,$20 "#STR(#PC,$04,$20)".
@ $EAE0 label=Messaging_Freeze
  $EAE0,$20 "#STR(#PC,$04,$20)".

c $EB00 Get User-Defined Keys Input
@ $EB00 label=UserDefinedKeysInput
D $EB00 Reads the player's input when using either the AGF interface or keys
. chosen by the player.
R $EB00 O:A The player's input
N $EB00 Set the keyboard up to read the next keypress.
  $EB00,$04 Write #N$00 (cursor type "C", "K" or "L") to *#SKOOLKID$5C41(MODE).
  $EB04,$04 Set CAPS LOCK on, using bit 3 of *#SKOOLKID$5C6A(FLAGS2).
N $EB08 Fetch the last key pressed, or use #N$00 if there hasn't been a new one.
  $EB08,$03 Point #REGhl at #SKOOLKID$5C3B(FLAGS).
  $EB0B,$01 Start with no key being pressed.
  $EB0C,$02 Test if a new key has been pressed.
  $EB0E,$02 Reset the "new key" flag, ready for the next keypress.
  $EB10,$02 Point #REGhl at #SKOOLKID$5C08(LAST_K).
  $EB12,$02 Jump to #R$EB15 if there isn't a new keypress.
  $EB14,$01 Fetch the key which was pressed.
N $EB15 Compare the key to each of the controls chosen by the player. The
. directions are described at #R$7828.
@ $EB15 label=UserDefinedKeysInput_TestLeft
  $EB15,$03 Point #REGhl at #R$7853.
  $EB18,$02 Start with no directions set in #REGb.
  $EB1A,$05 No operation.
  $EB1F,$03 Jump to #R$EB24 if this isn't the key for left.
  $EB22,$02 Set the direction to left (#N$02).
N $EB24 Test the key for right.
@ $EB24 label=UserDefinedKeysInput_TestRight
  $EB24,$01 Move to the next control.
  $EB25,$03 Jump to #R$EB2A if this isn't the key for right.
  $EB28,$02 Set the direction to right (#N$01).
N $EB2A Test the key for up.
@ $EB2A label=UserDefinedKeysInput_TestUp
  $EB2A,$01 Move to the next control.
  $EB2B,$03 Jump to #R$EB30 if this isn't the key for up.
  $EB2E,$02 Set the direction to up (#N$08).
N $EB30 Test the key for down.
@ $EB30 label=UserDefinedKeysInput_TestDown
  $EB30,$01 Move to the next control.
  $EB31,$03 Jump to #R$EB36 if this isn't the key for down.
  $EB34,$02 Set the direction to down (#N$04).
N $EB36 Test the key for freeze.
@ $EB36 label=UserDefinedKeysInput_TestFreeze
  $EB36,$01 Move to the next control.
  $EB37,$03 Jump to #R$EB3C if this isn't the key for freeze.
  $EB3A,$02 Set the input to freeze (#N$10).
N $EB3C Combine this with the previous input, so that each keypress is returned
. twice.
@ $EB3C label=UserDefinedKeysInput_Combine
  $EB3C,$01 Point #REGhl at #R$7858.
  $EB3D,$02 Fetch the previous input, and add the new input to it.
  $EB3F,$01 Store only the new input, ready for the next time.
  $EB40,$01 Return.

u $EB41

c $EB43 Display Change Controls
@ $EB43 label=DisplayChangeControls
D $EB43 Lets the player choose new control keys.
N $EB43 #PUSHS #UDGTABLE(default,centre) {
. #SIM(start=$E821,stop=$E8C0)#SIM(start=$EB43,stop=$E8DD)
. #SCR$02(change-controls)
. } UDGTABLE# #POPS
  $EB43,$03 Point #REGhl at #R$E900.
  $EB46,$02 Set a counter in #REGc for #N$04 blocks of text.
  $EB48,$01 Switch to the shadow registers.
  $EB49,$03 Point #REGde' at #N$4060 (screen buffer).
  $EB4C,$01 Switch back to the normal registers.
N $EB4D Re-use the same printing routine as the start screen.
  $EB4D,$03 Call #R$E8CA.
  $EB50,$06 Write #N$01 to both *#SKOOLKID$5C09(REPDEL) and
. *#SKOOLKID$5C0A(REPPER), so that keys repeat as fast as possible.
N $EB56 Add a little pause to debounce the keypress from the previous page.
  $EB56,$03 Set a delay counter in #REGhl of #N$10000.
@ $EB59 label=ChangeControls_DebounceLoop
  $EB59,$05 Count the delay down to zero.
N $EB5E Get input from the keyboard.
@ $EB5E label=ChangeControls_InputLoop
  $EB5E,$03 Call #R$6828.
  $EB61,$03 Jump to #R$EB5E until any key is pressed.
N $EB64 Test if "keyboard/ standard" control has been selected.
  $EB64,$03 Point #REGhl at #R$6828.
  $EB67,$04 Jump to #R$EB6F if a key from the top row has not been pressed.
N $EB6B Store the control method which the player selected.
@ $EB6B label=SetControlMethod
  $EB6B,$03 Write #REGhl to *#R$7850.
  $EB6E,$01 Return.
N $EB6F Test if "kempston joystick" control has been selected.
@ $EB6F label=ChangeControls_TestIfKempston
  $EB6F,$03 Point #REGhl at #R$E8F6.
  $EB72,$04 Jump to #R$EB6B if a key from the second row has been pressed.
N $EB76 Handle both AGF interface and "other" (user defined keys) selections.
. They share the same control method, and only the keys are different.
  $EB76,$06 Write #R$EB00 to *#R$7850.
  $EB7C,$05 Jump to #R$EC1E if a key from the third row has been pressed.
  $EB81,$02 No operation.
N $EB83 Ask the user to set user-defined keys.
N $EB83 #PUSHS #UDGTABLE(default,centre) {
. #SIM(start=$749C,stop=$74A8)#SIM(start=$EB86,stop=$EBB3)
. #SCR$02(user-defined-left)
. } UDGTABLE# #POPS
  $EB83,$03 Call #R$EBE3.
N $EB86 Set the attributes for the two rows of text.
  $EB86,$03 Point #REGhl at #N$5900 (attribute buffer).
  $EB89,$02 Set a counter in #REGb for #N$40 attributes.
@ $EB8B label=UserDefinedControls_ColourLoop
  $EB8B,$02 Write #COLOUR$85 to the attribute buffer.
  $EB8D,$01 Move on to the next attribute.
  $EB8E,$02 Decrease the attribute counter by one and loop back to #R$EB8B until
. both rows are done.
N $EB90 The text goes in the middle third of the screen, so set the high byte of
. the screen position here. Only the low byte changes from now on.
  $EB90,$01 Switch to the shadow registers.
  $EB91,$02 Set #REGd' to #N$48.
  $EB93,$01 Switch back to the normal registers.
N $EB94 Loop through each control and allow the user to set it.
  $EB94,$02 Set a counter in #REGb for #N$05 controls.
  $EB96,$03 Point #REGhl at #R$EA60, which is followed by the names of the other
. controls.
  $EB99,$03 Point #REGde at #R$7853.
N $EB9C Print the name of this control on the second row of text.
@ $EB9C label=UserDefinedControls_Loop
  $EB9C,$01 Stash the control counter on the stack.
  $EB9D,$01 Switch to the shadow registers.
  $EB9E,$02 Point #REGde' at #N$4820 (screen buffer).
  $EBA0,$01 Switch back to the normal registers.
  $EBA1,$02 Set a counter in #REGb for #N$20 characters.
  $EBA3,$03 Call #R$74D3.
  $EBA6,$01 Stash the pointer to the next control's name on the stack.
N $EBA7 Print "change controls for" on the row above it.
  $EBA7,$01 Switch to the shadow registers.
  $EBA8,$02 Point #REGde' at #N$4800 (screen buffer).
  $EBAA,$01 Switch back to the normal registers.
  $EBAB,$03 Point #REGhl at #R$EA00.
  $EBAE,$02 Set a counter in #REGb for #N$20 characters.
  $EBB0,$03 Call #R$74D3.
N $EBB3 Use the keyboard routine in the ROM to wait for a keypress.
  $EBB3,$04 Write #N$00 (cursor type "C", "K" or "L") to *#SKOOLKID$5C41(MODE).
  $EBB7,$04 Set CAPS LOCK on, using bit 3 of *#SKOOLKID$5C6A(FLAGS2).
  $EBBB,$03 Point #REGhl at #SKOOLKID$5C3B(FLAGS).
  $EBBE,$02 Reset bit 5, which the ROM sets when a new key has been pressed.
@ $EBC0 label=UserDefinedControls_InputLoop
  $EBC0,$01 Call #SKOOLKID$0038(MASK_INT) to read the keyboard.
  $EBC1,$04 Jump to #R$EBC0 until any key is pressed.
N $EBC5 Fetch the user keypress.
  $EBC5,$03 Fetch the key from *#SKOOLKID$5C08(LAST_K).
  $EBC8,$01 Write the keypress to the current position in *#R$7853.
  $EBC9,$01 Move onto the next control key.
N $EBCA Warn the user that we debounce using pauses rather than wait for the key
. to be released.
N $EBCA #PUSHS #UDGTABLE(default,centre) {
. #SIM(start=$749C,stop=$74A8)#SIM(start=$EB86,stop=$EBB3)#SIM(start=$EBCA,stop=$EBD6)
. #SCR$02(user-defined-warning)
. } UDGTABLE# #POPS
  $EBCA,$03 Point #REGhl at #R$EA20.
  $EBCD,$02 Set a counter in #REGb for #N$40 characters, which covers both rows
. of text.
  $EBCF,$01 Switch to the shadow registers.
  $EBD0,$02 Point #REGde' at #N$4800 (screen buffer).
  $EBD2,$01 Switch back to the normal registers.
  $EBD3,$03 Call #R$74D3.
  $EBD6,$03 No operation.
  $EBD9,$03 Debounce using #R$EBE6.
  $EBDC,$02 No operation.
  $EBDE,$02 Restore the control name pointer and the control counter from the
. stack.
  $EBE0,$02 Decrease the control counter by one and loop back to #R$EB9C until
. all of the controls have been set.
  $EBE2,$01 Return.

c $EBE3 Clear Screen And Pause
@ $EBE3 label=ClearScreen_Pause
E $EBE3 Continue on to #R$EBE6.
  $EBE3,$03 Call #R$749C.

c $EBE6 Long Pause
@ $EBE6 label=PauseLong
D $EBE6 Pauses for about 2.4 seconds, by counting down #N$10000 steps #N$05
. times.
  $EBE6,$02 Set a counter in #REGb of #N$05 countdowns.
  $EBE8,$03 Start the countdown from #N($0000,$04,$04), which wraps around to
. #N$FFFF on the first step.
@ $EBEB label=PauseLong_Loop
  $EBEB,$01 Decrease the countdown by one.
  $EBEC,$04 Jump back to #R$EBEB until this countdown is over.
  $EBF0,$02 Decrease the countdown counter by one and loop back to #R$EBEB until
. all of them are done.
  $EBF2,$01 Return.

c $EBF3 Frame Synchronisation
@ $EBF3 label=WaitForNextFrame
D $EBF3 Waits for the next frame, and then jumps to the game loop.
  $EBF3,$03 Fetch *#R$785A.
N $EBF6 #R$6CAA joins here to start the game, with its own frame to wait for in
. #REGa.
@ $EBF6 label=WaitForFrameChange
  $EBF6,$03 Point #REGhl at #SKOOLKID$5C78(FRAMES).
N $EBF9 Wait loop, hold further execution until the frame counter changes to the
. value in #REGa.
@ $EBF9 label=FrameSyncLoop
  $EBF9,$03 Keep jumping back to #R$EBF9 until *#SKOOLKID$5C78(FRAMES) matches
. this.
  $EBFC,$03 Jump to #R$6C00.

u $EBFF

c $EC00 Frame Synchronisation Check
@ $EC00 label=FrameSyncCheck
D $EC00 Check if this is a new video frame and jump to the game loop if it is.
  $EC00,$01 Switch to the shadow registers.
  $EC01,$01 Save the #REGa register to #REGc' temporarily.
  $EC02,$07 Compare *#R$785A to *#SKOOLKID$5C78(FRAMES).
  $EC09,$01 Restore #REGa back to its original value.
  $EC0A,$01 Switch back to the normal registers.
  $EC0B,$01 Return if this is still the same frame.
  $EC0C,$03 Jump to #R$6C00 if a new frame has started.

c $EC0F Remove All Objects
@ $EC0F label=RemoveAllObjects
D $EC0F Clears the level of objects, ready for the race with the ghostrider. The
. first and last sections never have any, so this covers the #N$0A sections in
. between, with #N$08 objects each.
  $EC0F,$03 Point #REGhl at the first object of the second section, #R$FA40.
  $EC12,$03 Set the size of each object in #REGde (#N($0008,$04,$04) bytes).
  $EC15,$02 Set a counter in #REGb of #N$50 objects.
@ $EC17 label=RemoveAllObjects_Loop
  $EC17,$02 Mark the object as removed.
  $EC19,$01 Move to the next object.
  $EC1A,$02 Decrease the object counter by one and loop back to #R$EC17 until
. all of the objects have been removed.
  $EC1C,$01 Return.

u $EC1D

c $EC1E Set AGF Interface Controller
@ $EC1E label=SetAGFController
D $EC1E Sets the player's keys to the ones which the AGF interface sends.
  $EC1E,$03 Point #REGhl at #R$785B.
  $EC21,$03 Point #REGde at #R$7853.
  $EC24,$03 Set a counter in #REGbc of #N($0005,$04,$04) keys.
  $EC27,$02 Copy the keys.
  $EC29,$01 Return.

c $EC2A Hit Ghostrider Again
@ $EC2A label=HitGhostriderAgain
D $EC2A The player hit the ghostrider after the race had already started. This
. leaves them with their last life, and then makes them crash.
  $EC2A,$05 Write #N$01 to *#R$7839.
N $EC2F The crash marks whatever #REGhl points to as removed. There is no object
. to remove this time, so use the race flag.
  $EC2F,$03 Point #REGhl at #R$7840.
  $EC32,$03 Jump to #R$775F.

c $EC35 Play Melody
@ $EC35 label=PlayMelody
D $EC35 Plays a melody, and changes the border colour for each note. Each note
. is three bytes: a delay which sets the pitch, and then a two byte length.
R $EC35 HL Pointer to music data
  $EC35,$01 Disable interrupts, so that they don't upset the timing.
  $EC36,$01 Start with the speaker off, and the border set to #INK$00.
N $EC37 Fetch the next note.
@ $EC37 label=FetchNote
  $EC37,$01 Fetch the pitch.
N $EC38 Check for the terminator (#N$FF).
  $EC38,$03 Jump to #R$EC3D if this isn't the terminator.
N $EC3B The terminator (#N$FF) was reached so return.
  $EC3B,$01 Enable interrupts.
  $EC3C,$01 Return.
N $EC3D Restore the real value of the note after the terminator check.
@ $EC3D label=PlayingMelody
  $EC3D,$01 Take off the one which was added by the check.
  $EC3E,$01 Move to the length of the note.
  $EC3F,$03 Fetch the length into #REGde.
  $EC42,$01 Move to the next note.
N $EC43 Flip the speaker until the note has finished.
@ $EC43 label=PlayMelody_Speaker
  $EC43,$02 Send #REGa to the speaker and border (port #N$FE).
  $EC45,$01 Set the delay counter in #REGb to the pitch.
  $EC46,$02,b$01 Flip the speaker bit (bit 4) for next time.
@ $EC48 label=PlayMelody_Loop
  $EC48,$02 Count the delay down to zero.
  $EC4A,$01 Keep a copy of the speaker and border value in #REGb.
  $EC4B,$01 Decrease the length of the note by one.
  $EC4C,$02 Check if the note has finished.
  $EC4E,$01 Restore the speaker and border value.
  $EC4F,$02 Jump back to #R$EC43 until the note has finished.
N $EC51 Leave a short gap between the notes.
  $EC51,$02 Set a delay counter in #REGde of #N$0F00.
@ $EC53 label=PlayMelody_Pause
  $EC53,$05 Count the delay down to zero.
N $EC58 Change the border colour for the next note.
  $EC58,$01 Restore the speaker and border value.
  $EC59,$01 Move on to the next border colour.
  $EC5A,$02,b$01 Keep only bits 0-2 (the border colour) and bit 4 (the speaker).
  $EC5C,$02 Jump to #R$EC37.

c $EC5E Sounds: Level Complete
@ $EC5E label=Sounds_LevelComplete
N $EC5E #HTML(#AUDIO0(level-complete.wav)(#INCLUDE(LevelComplete)))
  $EC5E,$03 Point #REGhl at #R$EEE8.
  $EC61,$02 Jump to #R$EC35.

c $EC63 Sounds: The Race Is On!
@ $EC63 label=Sounds_TheRaceIsOn
N $EC63 #HTML(#AUDIO0(race-is-on.wav)(#INCLUDE(RaceIsOn)))
  $EC63,$03 Point #REGhl at #R$EF4F.
  $EC66,$02 Jump to #R$EC35.

c $EC68 Sounds: Ghostrider Has Finished
@ $EC68 label=Sounds_GhostriderFinished
N $EC68 #HTML(#AUDIO0(ghostrider-finished.wav)(#INCLUDE(GhostriderFinished)))
  $EC68,$03 Point #REGhl at #R$EFC2.
  $EC6B,$02 Jump to #R$EC35.

u $EC6D

c $EC6E Player Typed Input
@ $EC6E label=PlayerTypedInput
  $EC6E,$04 Write #N$00 (cursor type "C", "K" or "L") to
. *#SKOOLKID$5C41(MODE).
  $EC72,$04 Set CAPS LOCK on, using bit 3 of *#SKOOLKID$5C6A(FLAGS2).
  $EC76,$05 Reset bit 5 of *#SKOOLKID$5C3B(FLAGS), which resets "when a new key
. has been pressed".
@ $EC7B label=PlayerTypedInput_Loop
  $EC7B,$04 Keep jumping back to #R$EC7B until a key was pressed.
N $EC7F Check which key was pressed.
  $EC7F,$03 Fetch the last key pressed from *#SKOOLKID$5C08(LAST_K).
N $EC82 The jump lands one byte into the instruction at #R$EC6E, which looks
. like a mistake. The bytes there are run as a different instruction, which
. writes #N$07 to *#SKOOLKID$5C3B(FLAGS) instead of setting the cursor type.
  $EC82,$04 Jump to #R$EC6E(#N$EC6F) if the ASCII value of the pressed key is
. #N$80 or higher (anything higher is invalid).
  $EC86,$03 Return if the ASCII value is lower than #N$60.
  $EC89,$02 Reset bit 5 of #REGa.
  $EC8B,$01 Return.

u $EC8C

c $EC8E Print Instructions
@ $EC8E label=PrintInstructions
D $EC8E Prints one page of instructions, which is #N$0280 characters long. It's
. split into three parts, as each third of the screen has to be printed
. separately.
R $EC8E HL Instructions page pointer
R $EC8E O:HL Pointer to the next page
N $EC8E Print the top third, which leaves room for the banner.
  $EC8E,$01 Switch to the shadow registers.
  $EC8F,$03 Point #REGde' at #N$4060 (screen buffer).
  $EC92,$01 Switch back to the normal registers.
  $EC93,$02 Set a counter in #REGb of #N$A0 characters (five rows).
  $EC95,$03 Call #R$74D3.
N $EC98 Print the middle third. The counter is already zero, which prints
. #N$0100 characters (eight rows).
  $EC98,$01 Switch to the shadow registers.
  $EC99,$03 Point #REGde' at #N$4800 (screen buffer).
  $EC9C,$01 Switch back to the normal registers.
  $EC9D,$03 Call #R$74D3.
N $ECA0 Print the bottom third, which leaves room for the footer.
  $ECA0,$01 Switch to the shadow registers.
  $ECA1,$03 Point #REGde' at #N$5000 (screen buffer).
  $ECA4,$01 Switch back to the normal registers.
  $ECA5,$02 Set a counter in #REGb of #N$E0 characters (seven rows).
  $ECA7,$03 Call #R$74D3.
  $ECAA,$01 Return.

c $ECAB Check Password
@ $ECAB label=CheckPassword
D $ECAB Asks for the code of the level to start from. Pressing "ENTER" instead
. starts from the first level.
  $ECAB,$06 Set *#SKOOLKID$5C09(REPDEL) to #N$23 and *#SKOOLKID$5C0A(REPPER) to
. #N($0A), so that keys don't repeat too quickly for typing.
  $ECB1,$03 Call #R$749C.
N $ECB4 Set the attributes for the two rows of messaging.
  $ECB4,$03 Point #REGhl at #N$5900 (attribute buffer).
  $ECB7,$02 Set a counter in #REGb for #N$40 attributes.
@ $ECB9 label=CheckPassword_GreenLoop
  $ECB9,$02 Write #COLOUR$04 to the attribute buffer.
  $ECBB,$01 Move on to the next attribute.
  $ECBC,$02 Decrease the attribute counter by one and loop back to #R$ECB9 until
. both rows are done.
N $ECBE Print "#STR($EE14,$03,$20)" to the screen, with "#STR($EE34,$03,$20)" on
. the row below it.
  $ECBE,$01 Switch to the shadow registers.
  $ECBF,$03 Point #REGde' at #N$4800 (screen buffer).
  $ECC2,$01 Switch back to the normal registers.
  $ECC3,$02 Set a counter in #REGb for #N$40 characters.
  $ECC5,$03 Point #REGhl at #R$EE14.
  $ECC8,$03 Call #R$74D3.
  $ECCB,$03 Call #R$EC6E.
  $ECCE,$04 Jump to #R$ECDB if the player pressed anything other than "ENTER"
. (#N$0D).
N $ECD2 Either the player pressed "ENTER" to skip entering a code, or the code
. was correct.
@ $ECD2 label=StartGame
  $ECD2,$06 Write #N$01 to both *#SKOOLKID$5C09(REPDEL) and
. *#SKOOLKID$5C0A(REPPER).
  $ECD8,$03 Jump to #R$6CAA.
N $ECDB The player is entering a code, and this is the first letter. #R$782E
. isn't needed until the game starts, so the code is stored there.
@ $ECDB label=CheckPassword_Input
  $ECDB,$03 Point #REGde at #R$782E.
  $ECDE,$01 Store the first letter.
N $ECDF Blank out the second row of messaging, as "ENTER" can't be used to skip
. any more.
  $ECDF,$01 Switch to the shadow registers.
  $ECE0,$02 Point #REGde' at #N$4820 (screen buffer).
  $ECE2,$01 Switch back to the normal registers.
  $ECE3,$03 Point #REGhl at #R$E9A0.
  $ECE6,$02 Set a counter in #REGb for #N$20 characters.
  $ECE8,$03 Call #R$74D3.
  $ECEB,$02 Set a counter in #REGb for the other #N$04 letters.
  $ECED,$03 Point #REGhl at #R$EEB4.
N $ECF0 Change "1ST" in the messaging to "2ND", "3RD" and so on, and fetch each
. letter.
@ $ECF0 label=NumberSuffix
  $ECF0,$01 Switch to the shadow registers.
  $ECF1,$02 Point #REGde' at the "1ST", #N$4809 (screen buffer).
  $ECF3,$01 Switch back to the normal registers.
  $ECF4,$01 Stash the letter counter on the stack.
  $ECF5,$02 Set a counter in #REGb for #N$03 characters.
  $ECF7,$03 Call #R$74D3.
  $ECFA,$01 Restore the letter counter from the stack.
  $ECFB,$01 Stash the pointer to the next number on the stack.
  $ECFC,$03 Call #R$EC6E.
  $ECFF,$01 Restore the pointer to the next number from the stack.
  $ED00,$02 Store this letter after the last one.
  $ED02,$02 Decrease the letter counter by one and loop back to #R$ECF0 until
. the whole code has been entered.
N $ED04 Test if any of the passwords match the input.
  $ED04,$02 Set a counter in #REGc for #N$07 passwords.
  $ED06,$03 Point #REGhl at #R$EEC0.
N $ED09 Compare the input to this password.
@ $ED09 label=CheckPassword_Loop
  $ED09,$02 Point #REGde back at the first letter of the input (#R$782E).
  $ED0B,$02 Set a counter in #REGb for #N$05 letters.
@ $ED0D label=CheckLetter_Loop
  $ED0D,$01 Fetch a letter of the input.
  $ED0E,$01 Move on to the next letter of the input.
  $ED0F,$03 Jump to #R$ED1D if this isn't the same as the letter in the
. password.
N $ED12 There's a match, move onto the next letter of this password.
  $ED12,$01 Move on to the next letter of the password.
  $ED13,$02 Decrease the letter counter by one and loop back to #R$ED0D until
. every letter has been checked.
N $ED15 Success! This password is a match! The passwords are in level order
. starting from the second level, and the password counter counts down from
. #N$07. Taking the counter away from #N$07 gives the level before the one to
. play, and #R$7200 then moves on to the next level.
  $ED15,$03 Set #REGa to #N$07 minus the password counter.
  $ED18,$03 Write this to *#R$7820.
  $ED1B,$02 Jump to #R$ECD2.
N $ED1D This password didn't match, so skip the rest of its letters to move onto
. the next one.
@ $ED1D label=NextPassword
  $ED1D,$01 Move on to the next letter of the password.
  $ED1E,$02 Decrease the letter counter by one and loop back to #R$ED1D until
. this is the start of the next password.
  $ED20,$03 Jump back to #R$ED09 until all of the passwords have been checked.
N $ED23 All passwords have been checked, let the player know their password was
. entered incorrectly.
  $ED23,$01 Switch to the shadow registers.
  $ED24,$02 Point #REGde' at #N$4800 (screen buffer).
  $ED26,$01 Switch back to the normal registers.
  $ED27,$03 Point #REGhl at #R$EE54.
  $ED2A,$02 Set a counter in #REGb for #N$20 characters.
  $ED2C,$03 Call #R$74D3.
  $ED2F,$03 Pause using #R$EBE6, so that the message can be read.
  $ED32,$03 Jump to #R$ECAB to ask again.

u $ED35

c $ED39 Get Level Password
@ $ED39 label=GetLevelPassword
D $ED39 Puts the password for the next level into the message which is shown
. when a level has been completed.
  $ED39,$03 Call #R$7552.
N $ED3C Each password is #N$05 letters long. The level which was just completed
. counts from #N($00), and the first password is for the second level, so this
. finds the password for the next level.
  $ED3C,$08 Set #REGc to the current level (*#R$7820) * #N$05.
  $ED44,$02 Set #REGb to #N($00), so that #REGbc is the offset.
  $ED46,$04 Point #REGhl at the password, by adding the offset to #R$EEC0.
  $ED4A,$03 Point #REGde at the password in the message, #R$BAC6(#N$BACF).
  $ED4D,$02 Set a counter in #REGbc of #N$05 letters.
  $ED4F,$02 Copy the password into the message.
  $ED51,$01 Return.

c $ED52 Display Playing Instructions
@ $ED52 label=DisplayInstructions
D $ED52 Shows the four pages of instructions one at a time, and waits for a key
. to be pressed after each one.
N $ED52 Print the "#STR($EE74,$03,$20)" banner on the top row.
  $ED52,$01 Switch to the shadow registers.
  $ED53,$03 Point #REGde' at #N$4000 (screen buffer).
  $ED56,$01 Switch back to the normal registers.
  $ED57,$03 Point #REGhl at #R$EE74.
  $ED5A,$02 Set a counter in #REGb for #N$20 characters.
  $ED5C,$03 Call #R$74D3.
N $ED5F Print the "#STR($EE94,$03,$20)" footer messaging. It stays there for all
. of the pages.
  $ED5F,$02 Set #REGa to #COLOUR$9F.
  $ED61,$03 Point #REGhl at #R$EE94.
  $ED64,$03 Call #R$74C3.
N $ED67 Display the instructions for page one.
N $ED67 #PUSHS #UDGTABLE(default,centre) {
. #SIM(start=$E821,stop=$E8C0)#SIM(start=$ED52,stop=$ED8C)
. #SCR$02(instruction-01)
. } UDGTABLE# #POPS
N $ED67 Set the attributes. This page has four bands of colour, which start from
. the third row of the screen.
  $ED67,$03 Point #REGhl at #N$5840 (attribute buffer).
  $ED6A,$02 Set a counter in #REGb for #N$A0 attributes (five rows).
@ $ED6C label=Instructions_FirstPage_CyanLoop
  $ED6C,$02 Write #COLOUR$28 to the attribute buffer.
  $ED6E,$01 Move on to the next attribute.
  $ED6F,$02 Decrease the attribute counter by one and loop back to #R$ED6C until
. these rows are done.
  $ED71,$02 Set a counter in #REGb for #N$C0 attributes (six rows).
@ $ED73 label=Instructions_FirstPage_YellowLoop
  $ED73,$02 Write #COLOUR$30 to the attribute buffer.
  $ED75,$01 Move on to the next attribute.
  $ED76,$02 Decrease the attribute counter by one and loop back to #R$ED73 until
. these rows are done.
  $ED78,$02 Set a counter in #REGb for #N$E0 attributes (seven rows).
@ $ED7A label=Instructions_FirstPage_GreenLoop
  $ED7A,$02 Write #COLOUR$20 to the attribute buffer.
  $ED7C,$01 Move on to the next attribute.
  $ED7D,$02 Decrease the attribute counter by one and loop back to #R$ED7A until
. these rows are done.
  $ED7F,$02 Set a counter in #REGb for #N$60 attributes (three rows).
@ $ED81 label=Instructions_FirstPage_SecondCyanLoop
  $ED81,$02 Write #COLOUR$28 to the attribute buffer.
  $ED83,$01 Move on to the next attribute.
  $ED84,$02 Decrease the attribute counter by one and loop back to #R$ED81 until
. these rows are done.
N $ED86 Now display the text for page one on the screen.
  $ED86,$03 Point #REGhl at #R$F000.
  $ED89,$03 Call #R$EC8E.
N $ED8C The text pointer has reached the start of the next page, so keep hold of
. it while waiting for a key.
  $ED8C,$01 Stash the text pointer on the stack.
  $ED8D,$03 Debounce using #R$EBE6.
@ $ED90 label=Instructions_InputLoop_FirstPage
  $ED90,$03 Call #R$6828.
  $ED93,$03 Jump to #R$ED90 until any key is pressed.
N $ED96 Display the instructions for page two.
N $ED96 #PUSHS #UDGTABLE(default,centre) {
. #SIM(start=$E821,stop=$E8C0)#SIM(start=$ED52,stop=$ED8D)#SIM(start=$ED96,stop=$EDA7)
. #SCR$02(instruction-02)
. } UDGTABLE# #POPS
N $ED96 Set the attributes. This page is all one colour.
  $ED96,$05 Write #COLOUR$0F to #N$5840 (attribute buffer).
  $ED9B,$03 Point #REGde at the next attribute, #N$5841 (attribute buffer).
  $ED9E,$03 Set a counter in #REGbc for the other #N$029F attributes, which is
. everything above the footer.
  $EDA1,$02 Copy #COLOUR$0F to the rest of the page.
N $EDA3 Now display the text for page two on the screen.
  $EDA3,$01 Restore the text pointer from the stack.
  $EDA4,$03 Call #R$EC8E.
  $EDA7,$01 Stash the text pointer on the stack.
  $EDA8,$03 Debounce using #R$EBE6.
@ $EDAB label=Instructions_InputLoop_SecondPage
  $EDAB,$03 Call #R$6828.
  $EDAE,$03 Jump to #R$EDAB until any key is pressed.
N $EDB1 Display the instructions for page three.
N $EDB1 #PUSHS #UDGTABLE(default,centre) {
. #SIM(start=$E821,stop=$E8C0)#SIM(start=$ED52,stop=$ED8D)#SIM(start=$ED96,stop=$EDA8)#SIM(start=$EDB1,stop=$EDE4)
. #SCR$02(instruction-03)
. } UDGTABLE# #POPS
N $EDB1 Set the attributes. The top of this page keeps the colour of page two,
. with three bands of colour below it.
  $EDB1,$03 Point #REGhl at #N$5960 (attribute buffer).
  $EDB4,$02 Set a counter in #REGb for #N$80 attributes (four rows).
@ $EDB6 label=Instructions_ThirdPage_CyanLoop
  $EDB6,$02 Write #COLOUR$28 to the attribute buffer.
  $EDB8,$01 Move on to the next attribute.
  $EDB9,$02 Decrease the attribute counter by one and loop back to #R$EDB6 until
. these rows are done.
  $EDBB,$02 Set a counter in #REGb for #N$A0 attributes (five rows).
@ $EDBD label=Instructions_ThirdPage_GreenLoop
  $EDBD,$02 Write #COLOUR$20 to the attribute buffer.
  $EDBF,$01 Move on to the next attribute.
  $EDC0,$02 Decrease the attribute counter by one and loop back to #R$EDBD until
. these rows are done.
  $EDC2,$02 Set a counter in #REGb for #N$60 attributes (three rows).
@ $EDC4 label=Instructions_ThirdPage_YellowLoop
  $EDC4,$02 Write #COLOUR$30 to the attribute buffer.
  $EDC6,$01 Move on to the next attribute.
  $EDC7,$02 Decrease the attribute counter by one and loop back to #R$EDC4 until
. these rows are done.
N $EDC9 Colour the "keys" guide. The four rows of keys have an empty row between
. each of them.
  $EDC9,$03 Point #REGhl at #N$5860 (attribute buffer).
  $EDCC,$03 Set #REGde to #N($0037,$04,$04), which is added at the end of each
. row of keys. This is the #N$17 columns left on the row, and then the empty row
. (#N$20).
  $EDCF,$02 Set a counter in #REGc for #N$04 rows of keys.
@ $EDD1 label=HighlightKeys_RowLoop
  $EDD1,$02 Set a counter in #REGb for #N$09 columns.
@ $EDD3 label=HighlightKeys_LineLoop
  $EDD3,$02 Write #COLOUR$1B to the attribute buffer.
  $EDD5,$01 Move on to the next column.
  $EDD6,$02 Decrease the column counter by one and loop back to #R$EDD3 until
. this row of keys is done.
  $EDD8,$01 Move down to the next row of keys.
  $EDD9,$03 Jump back to #R$EDD1 until all of the rows are done.
N $EDDC Leave a gap in the bottom row of keys.
  $EDDC,$02 Point #REGhl at #N$5924 (attribute buffer).
  $EDDE,$02 Write #COLOUR$09 to the attribute buffer.
N $EDE0 Now display the text for page three on the screen.
  $EDE0,$01 Restore the text pointer from the stack.
  $EDE1,$03 Call #R$EC8E.
  $EDE4,$01 Stash the text pointer on the stack.
  $EDE5,$03 Debounce using #R$EBE6.
@ $EDE8 label=Instructions_InputLoop_ThirdPage
  $EDE8,$03 Call #R$6828.
  $EDEB,$03 Jump to #R$EDE8 until any key is pressed.
N $EDEE Display the instructions for page four.
N $EDEE #PUSHS #UDGTABLE(default,centre) {
. #SIM(start=$E821,stop=$E8C0)#SIM(start=$ED52,stop=$ED8D)#SIM(start=$ED96,stop=$EDA8)#SIM(start=$EDB1,stop=$EDE5)#SIM(start=$EDEE,stop=$EDFF)
. #SCR$02(instruction-04)
. } UDGTABLE# #POPS
N $EDEE Set the attributes. This page is all one colour.
  $EDEE,$05 Write #COLOUR$30 to #N$5840 (attribute buffer).
  $EDF3,$03 Point #REGde at the next attribute, #N$5841 (attribute buffer).
  $EDF6,$03 Set a counter in #REGbc for the other #N$029F attributes, which is
. everything above the footer.
  $EDF9,$02 Copy #COLOUR$30 to the rest of the page.
N $EDFB Now display the text for page four on the screen. This is the last page,
. so the text pointer isn't needed after this.
  $EDFB,$01 Restore the text pointer from the stack.
  $EDFC,$03 Call #R$EC8E.
  $EDFF,$03 Debounce using #R$EBE6.
@ $EE02 label=Instructions_InputLoop_FourthPage
  $EE02,$03 Call #R$6828.
  $EE05,$03 Jump to #R$EE02 until any key is pressed.
  $EE08,$01 Return.

u $EE09

t $EE14 Messaging: Code Entry
@ $EE14 label=Messaging_CodeEntry
  $EE14,$40,$20 #TABLE(default,centre) #FOR$00,$20,$20(n,{ "#STR(#PC+n,$04,$20)"
. }, ) TABLE#

t $EE54 Messaging: Code Mistake
@ $EE54 label=Messaging_Mistake
  $EE54,$20 "#STR(#PC,$04,$20)".

t $EE74 Messaging: How To Play Wheelie
@ $EE74 label=Messaging_HowToPlay
  $EE74,$20 "#STR(#PC,$04,$20)".

t $EE94 Messaging: Press Any Key
@ $EE94 label=Messaging_PressAnyKey
  $EE94,$20 "#STR(#PC,$04,$20)".

t $EEB4 Messaging: Code Letter Position
@ $EEB4 label=Messaging_CodeLetterPosition
  $EEB4,$0C,$03

t $EEC0 Messaging: Passwords
@ $EEC0 label=Messaging_Passwords
D $EEC0 Checked by #R$ECAB.
  $EEC0,$05 Password for level #N($02+(#PC-$EEC0)/$05).
L $EEC0,$05,$07

t $EEE3 Messaging: Final Password
@ $EEE3 label=Messaging_FinalPassword
D $EEE3 #R$ED39 shows this after completing the last level. It is the same as
. the last password in #R$EEC0, as the last level just repeats.
  $EEE3,$05 "#STR(#PC,$04,$05)".

b $EEE8 Melody Data: "Level Complete"
@ $EEE8 label=MelodyData_LevelComplete
D $EEE8 Played by #R$EC5E.
  $EEE8,$66,$03
  $EF4E,$01 Terminator.

b $EF4F Melody Data: "The Race Is On!"
@ $EF4F label=MelodyData_RaceIsOn
D $EF4F Played by #R$EC63.
  $EF4F,$72,$03
  $EFC1,$01 Terminator.

b $EFC2 Melody Data: "Ghostrider Has Finished"
@ $EFC2 label=MelodyData_GhostriderFinished
D $EFC2 Played by #R$EC68.
  $EFC2,$3C,$03
  $EFFE,$01 Terminator.

u $EFFF

t $F000 Messaging: Instructions (Page 1)
@ $F000 label=Messaging_Instructions_FirstPage
  $F000,$0280,$20 Page 1.

t $F280 Messaging: Instructions (Page 2)
@ $F280 label=Messaging_Instructions_SecondPage
  $F280,$0280,$20 Page 2.

t $F500 Messaging: Instructions (Page 3)
@ $F500 label=Messaging_Instructions_ThirdPage
  $F500,$0280,$20 Page 3.

t $F780 Messaging: Instructions (Page 4)
@ $F780 label=Messaging_Instructions_FourthPage
  $F780,$0280,$20 Page 4.

g $FA00 Objects
@ $FA00 label=Objects
D $FA00 The objects for the current level. Each of the #N$0C sections has #N$08
. objects, and each of these is #N$08 bytes. See #R$E600 for what the bytes
. mean.
N $FA00 Section #N($01+(#PC-$FA00)/$40).
B $FA00,$40,$08
L $FA00,$40,$0C
@ $FA40 label=Objects_SecondSection

u $FD00
B $FD00,$0100,$08

b $FE00 Data: Stack
@ $FE00 label=Data_Stack
D $FE00 The stack starts from the end of memory, and works its way down. The
. first byte is also the end of the copy made by #R$5D11.
  $FE00,$0200,$08
