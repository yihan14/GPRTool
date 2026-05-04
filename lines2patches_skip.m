function [polys] = lines2patches(lines, width)
%     [N, ~] = size(lines);
%     polys = polyshape.empty();
%     angles = zeros(N-1,1);
%     for i=1:N-1
%         dir = (lines(i+1,:) - lines(i, :));
%         dir_norm = dir./norm(dir);
%         angles(i) = atan2d(dir_norm(2), dir_norm(1));
%         dir_left = rotatevec(dir_norm, 90);
%         dir_right = rotatevec(dir_norm, -90);
%         polys(i) = polyshape([
%             lines(i,:)+dir_left*width/2;
%             lines(i+1,:)+dir_left*width/2;
%             lines(i+1,:)+dir_right*width/2;
%             lines(i,:)+dir_right*width/2;
%         ],'Simplify',false);
%     end
%     for i=1:N-2
%         angle_diff = abs(angles(i+1) - angles(i));
%         
%         if(angle_diff >= 45)
%             continue
%         end
%         polys(i).Vertices(2,:) = polys(i+1).Vertices(1,:);
%         polys(i).Vertices(3,:) = polys(i+1).Vertices(4,:);
%     end
% end
    % threshold for skip patches
    thresh = 7;
    [N, ~] = size(lines);
    count = 0;
    for i=1:N-1
        dir = (lines(i+1,:) - lines(i, :));
        if abs(dir(1)) < thresh && abs(dir(2)) < thresh
            count = count+1;
        end
    end
    polys = polyshape.empty();
    angles = zeros(count-1,1);
    indx = 1;
    for i=1:N-1
        dir = (lines(i+1,:) - lines(i, :));
        if abs(dir(1)) < thresh && abs(dir(2)) < thresh
            dir_norm = dir./norm(dir);
            angles(indx) = atan2d(dir_norm(2), dir_norm(1));
            dir_left = rotatevec(dir_norm, 90);
            dir_right = rotatevec(dir_norm, -90);
            polys(indx) = polyshape([
                lines(i,:)+dir_left*width/2;
                lines(i+1,:)+dir_left*width/2;
                lines(i+1,:)+dir_right*width/2;
                lines(i,:)+dir_right*width/2;
            ],'Simplify', false); % original version is 'True'; make it to be 'False' now
            indx = indx+1;
        end
    end
end

function [rotated] = rotatevec(vec, angle)
    R = [cosd(angle) -sind(angle); sind(angle) cosd(angle)];
    rotated = vec*R';
end