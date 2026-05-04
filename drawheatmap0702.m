function [img, transform] = drawheatmap(polygons, values, ppm)
    
    % Get the main motion direction from first 10 readings
    N = length(polygons);
    max_samples = 10;
    angles = zeros(1, min(N,max_samples));
    for i = 1 : min(N,max_samples)
        dir = polygons(i).Vertices(2,:) - polygons(i).Vertices(1,:);
        angles(i) = atan2d(dir(2),dir(1));
    end
    % Calculate rotation
    proposed_angle = median(angles);
    R = angle2rotation(-proposed_angle);

    points = zeros(N*4,2);
    for i=1:length(polygons)
        j = (i-1)*4+1;
        points(j:j+3,:) = polygons(i).Vertices;
    end
    rotation = [R(1,1) R(1,2) 0; R(2,1) R(2,2) 0; 0 0 1];
    points_t = points * rotation(1:2,1:2)';
    
    % Calculate translation componenets
    translation_x = -min(points_t(:,1));
    translation_y = -min(points_t(:,2));
    translation = [1 0 translation_x; 0 1 translation_y; 0 0 1];

    % calculate scaling
    scaling = [ppm 0 0; 0 ppm 0; 0 0 1];

%     transform = scaling * rotation * translation;   %%Order is important
    transform = scaling * translation * rotation;   %%Order is important
    points_t = round(transformpoints(points, transform));
    bounds = [min(points_t(:,1:2)); max(points_t(:,1:2))];

    % Transform scan polygons
    for i=1 : N
        j = (i-1)*4+1;
        polygons(i).Vertices = points_t(j:j+3,:);
    end

    % Draw scan polygons
    img = zeros(bounds(2,2)+1, bounds(2,1)+1); % Create canvas
    for i=1 : N
        [patch, mask, patch_bounds] = getimagepatch(polygons(i), values(:, i));
        cols = patch_bounds(1,1)+1 : patch_bounds(2,1)+1;
        rows = patch_bounds(1,2)+1 : patch_bounds(2,2)+1;
        img(rows, cols) = img(rows, cols).*(1-mask) + patch.*mask;
    end
end

function [rotation] = angle2rotation(angle)
    rotation = [cosd(angle) -sind(angle); sind(angle) cosd(angle)];
end

function [patch, mask, bounds] = getimagepatch(polygon, values)
    dir = polygon.Vertices(2,:) - polygon.Vertices(1,:);
    angle = atan2d(dir(2),dir(1));
    R = angle2rotation(-angle);
    rotation = [R(1,1) R(1,2) 0; R(2,1) R(2,2) 0; 0 0 1];
    points_r = transformpoints(polygon.Vertices, rotation);
    translation_x = -min(points_r(:,1));
    translation_y = -min(points_r(:,2));
    translation = [1 0 translation_x; 0 1 translation_y; 0 0 1];
    transform = translation * rotation;   %%Order is important
    
    bounds = [min(polygon.Vertices); max(polygon.Vertices)];
    H1 = bounds(1,2)+1; W1 = bounds(1,1)+1;
    H2 = bounds(2,2)+1; W2 = bounds(2,1)+1;

    points_t = transformpoints(polygon.Vertices, transform);
    bounds_t = [min(points_t); max(points_t)];
    X_t = bounds_t(2,1); Y_t = bounds_t(2,2);

    patch = zeros(H2-H1+1, W2-W1+1);
    mask = zeros(H2-H1+1, W2-W1+1);

    for r = H1:H2
        for c = W1:W2
            xy_t = transformpoints([c-1 r-1], transform);
            if(xy_t(1) < 0 || xy_t(2) < 0 || xy_t(1) > X_t || xy_t(2) > Y_t )
                continue;
            end            
            v_r = xy_t(1)/X_t;
            v = values(2)*v_r + values(1)*(1-v_r);
            patch(r-H1+1,c-W1+1) = v;
            mask(r-H1+1,c-W1+1) = 1;
        end
    end
end