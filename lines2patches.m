function [polys] = lines2patches(lines, width)
    % % Step 1: Remove nearly duplicate points to avoid zero-length segments
    % diffs = sqrt(sum(diff(lines).^2, 2));
    % lines = lines([true; diffs > 1e-4], :);  % Keep the first point and only sufficiently spaced points

    % Initialize variables
    N = size(lines, 1);
    polys = polyshape.empty();
    angles = zeros(N-1,1);

    % Step 2: Generate patches (rectangles) along each segment
    for i = 1:N-1
        dir = lines(i+1,:) - lines(i,:);
        if norm(dir) < 1e-6
            polys(i) = polyshape();  % Insert an empty patch to maintain index consistency
            continue
        end
        dir_norm = dir / norm(dir);
        angles(i) = atan2d(dir_norm(2), dir_norm(1));
        dir_left = rotatevec(dir_norm, 90);
        dir_right = rotatevec(dir_norm, -90);

        polys(i) = polyshape([
            lines(i,:) + dir_left * width/2;
            lines(i+1,:) + dir_left * width/2;
            lines(i+1,:) + dir_right * width/2;
            lines(i,:) + dir_right * width/2
        ], 'Simplify', true);  % Simplify to avoid rendering issues with overlapping vertices
    end

    % Step 3: Smooth transitions between patches with small angle changes
    for i = 1:length(polys)-1
        angle_diff = mod(abs(angles(i+1) - angles(i)), 360);
        if angle_diff >= 45
            continue
        end
        if ~isempty(polys(i).Vertices) && size(polys(i).Vertices,1) >= 4 && ...
           ~isempty(polys(i+1).Vertices) && size(polys(i+1).Vertices,1) >= 4
            polys(i).Vertices(2,:) = polys(i+1).Vertices(1,:);
            polys(i).Vertices(3,:) = polys(i+1).Vertices(4,:);
        end
    end
end

function rotated = rotatevec(vec, angle)
    % Rotate a 2D vector by a given angle (in degrees)
    R = [cosd(angle) -sind(angle); sind(angle) cosd(angle)];
    rotated = vec * R';
end
