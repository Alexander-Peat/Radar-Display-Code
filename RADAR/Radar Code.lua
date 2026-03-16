--3x3 monitor size: 96x96 pixels
--Maximum range of 4800 metres

targets_found = {false, false, false, false, false, false, false}
prev_targets_found = {false, false, false, false, false, false, false}
targets_distances = {-1, -1, -1, -1, -1, -1, -1}
targets_detection_time = {-1, -1, -1, -1, -1, -1, -1}
angle_on_detection = {-1, -1, -1, -1, -1, -1, -1}

targets_x = {0, 0, 0, 0, 0, 0, 0}
targets_y = {0, 0, 0 ,0 ,0 ,0, 0}
targets_age = {-1, -1, -1, -1, -1, -1, -1}

-- Tick function that will be executed every logic tick
function onTick()
	--Get the inputed display range:
	display_range = input.getNumber(31)

	--Get the angle of the line:
	raw_radar_rotation = input.getNumber(32)
	decimal_radar_rotation = raw_radar_rotation - math.floor(raw_radar_rotation)
	radar_rotation_degrees = decimal_radar_rotation * 360
	radar_rotation_radians = radar_rotation_degrees * 0.0174532925
	
	--Whether or not the targets have been found:
	for index = 1,7 do
		targets_found[index] = input.getBool(index)
	end
	
	--Target distances:
	for index = 1,7 do
		targets_distances[index] = input.getNumber((index * 4) + 1)
	end
	
	--Time since detection:	
	for index = 1,7 do
		targets_detection_time[index] = input.getNumber(index * 4)
	end
	
	--Detection angle:
	for index = 1,7 do
		if targets_found[1] and not prev_targets_found[1] then
    		angle_on_detection[1] = radar_rotation_radians
			targets_age[1] = 90
		end
	end

	prev_targets_found[1] = targets_found[1]
	targets_age[1] = targets_age[1] - 1
	
	--Test output:
	output.setBool(1, targets_found[1])
	output.setNumber(1, targets_distances[1])
end

-- Draw function that will be executed when this script renders to a screen
function onDraw()
	screen.setColor(0, 255, 0)

	--Range display:
	screen.drawText(76, 0, tostring(math.floor(display_range)))

	--The basic circle backgrounds:
	screen.drawCircle(47, 47, 47)
	screen.drawCircle(47, 47, 1)
	
	screen.setColor(0, 255, 0, 125)
	screen.drawCircle(47, 47, 31)
	screen.drawCircle(47, 47, 15)
	
	--The sweeping line:
	horizontal_correctional = math.cos(radar_rotation_radians) * 47
	vertical_correctional = math.sin(radar_rotation_radians) * 47
	screen.drawLine(47, 47, (47 + horizontal_correctional), (47 + vertical_correctional))
	
	--Calculate target coordinates:
	for index = 1,7 do
		if targets_found[index] == true and display_range <= 4800 then
			pixel_distance = 47 * (targets_distances[index] / display_range)
			targets_x[index] = 47 + (pixel_distance * math.cos(angle_on_detection[index]))
			targets_y[index] = 47 + (pixel_distance * math.sin(angle_on_detection[index]))
		end
	end
	
	screen.setColor(255, 0, 0)
	
	---Draw the targets:
	for index = 1,7 do
		if targets_age[index] > 0 and targets_age[index] ~= -1 then
			screen.drawCircle(targets_x[index], targets_y[index], 1)
		else 
			targets_age[index] = -1
		end
	end
end