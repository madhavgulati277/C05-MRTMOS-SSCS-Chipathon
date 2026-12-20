puts "VERSION [version]"
puts "PDK [tech name] [tech version]"
load MRTMOS_chip_final
select top cell
expand
puts "TOP [cellname list top]"
puts "ALL CELLS [cellname list allcells]"
drc style drc(full)
select top cell
drc check
drc catchup
drc count
drc why
drc find
puts [drc listall why]
puts "Recursive DRC [drc listall count total]"
puts "Box [box values]"
select top cell
extract path .
extract all
feedback save extraction.txt
feedback clear
ext2spice lvs
ext2spice -p . -o MRTMOS_chip_final_layout.spice
select top cell
gds write MRTMOS_chip_final.gds
feedback save gds.txt
quit -noprompt
