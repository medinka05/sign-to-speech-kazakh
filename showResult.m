function showResult(R)
% SHOWRESULT  Pictures for debugging and for the report figures.
% Left: glove mask at the hold frame + the hand path (red).
% Right: static -> skeleton (green), palm circle (blue), fingertips (red)
%        dynamic -> normalized trajectory that goes into DTW.

T = R.T;
figure('Name', char(R.label));

subplot(1, 2, 1);
imshow(T.mask{R.holdIdx}); hold on;
plot(T.cent(R.a:R.b, 1), T.cent(R.a:R.b, 2), 'r-', 'LineWidth', 2);   % path of the hand centroid
title(sprintf('mask + path, median speed %.2f', R.medSpeed));

subplot(1, 2, 2);
if R.isStatic
    F = R.F;
    imshow(F.mask); hold on;
    [sy, sx] = find(F.skel);
    plot(sx, sy, 'g.', 'MarkerSize', 4);                         % pruned skeleton
    viscircles(F.palm, F.r, 'Color', 'b');                       % palm centre + radius
    plot(F.tips(:,1), F.tips(:,2), 'ro', 'MarkerSize', 8, 'LineWidth', 2);  % fingertips
    title(sprintf('static: %s  (%d fingers, sol %.2f)', R.label, F.nFingers, F.solidity));
else
    plot(R.X(1,:), R.X(2,:), 'b.-'); axis ij equal; grid on;     % axis ij = y down, like the image
    title(sprintf('dynamic: %s  (DTW %.2f)', R.label, R.dist));
end
end
