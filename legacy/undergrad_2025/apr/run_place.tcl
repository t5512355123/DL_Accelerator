restoreDesign DBS/powerplan.dat core

createBasicPathGroups -expanded
get_path_groups
place_opt_design

saveDesign DBS/place core
