function [poly] = line2arrow(path, head_width, head_length)
    dir = (path(2,:) - path(1, :));
    length = norm(dir);
    dir_norm = dir./length;
    dir_left = rotatevec(dir_norm, 90);
    dir_right = rotatevec(dir_norm, -90);
    
    head_start = path(1,:) + dir_norm.*(length-min(length,head_length));
    poly = polyshape([
        head_start + dir_right.*head_width/2;
        path(2,:);
        head_start + dir_left.*head_width/2;
    ]);
end

function [rotated] = rotatevec(vec, angle)
    R = [cosd(angle) -sind(angle); sind(angle) cosd(angle)];
    rotated = vec*R';
end