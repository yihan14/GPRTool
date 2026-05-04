function decimal_deg = convert_DDmmsss_to_DD(ddmmsss, direction, isLatitude)
    % Convert based on whether it's latitude (DDmm.sss) or longitude (DDDmm.sss)
    if isLatitude
        degrees = floor(ddmmsss / 100);  % First 2 digits for latitude
    else
        degrees = floor(ddmmsss / 1000); % First 3 digits for longitude
    end
    
    % Extract minutes
    minutes = mod(ddmmsss, 100);  
    
    % Convert minutes to decimal degrees
    decimal_minutes = minutes / 60;
    
    % Compute final decimal degrees
    decimal_deg = degrees + decimal_minutes;
    
    % Adjust sign based on direction
    if direction == 'S' || direction == 'W'
        decimal_deg = -decimal_deg;
    end
end