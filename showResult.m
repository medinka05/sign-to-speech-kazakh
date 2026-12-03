function showResult(R)
% shows pictures of the result
% left: the glove mask and the hand path in red
% right: skeleton, palm and fingertips for a static sign, or the hand path for a dynamic sign

T = R.T;                                          % frame data of the clip
figure('Name', char(R.label));                    % new window with the sign name

subplot(1, 2, 1);                                 % left picture
imshow(T.mask{R.holdIdx}); hold on;               % show the mask
plot(T.cent(R.a:R.b, 1), T.cent(R.a:R.b, 2), 'r-', 'LineWidth', 2);   % draw the hand path
title(sprintf('mask + path, median speed %.2f', R.medSpeed));          % title

subplot(1, 2, 2);                                 % right picture
if R.isStatic                                     % for a static letter
    F = R.F;                                      % features of the hand
    imshow(F.mask); hold on;                      % show the hand mask
    [sy, sx] = find(F.skel);                      % pixels of the skeleton
    plot(sx, sy, 'g.', 'MarkerSize', 4);          % draw the skeleton in green
    viscircles(F.palm, F.r, 'Color', 'b');        % draw the palm circle in blue
    plot(F.tips(:,1), F.tips(:,2), 'ro', 'MarkerSize', 8, 'LineWidth', 2);  % draw the fingertips in red
    title(sprintf('static: %s  (%d fingers, sol %.2f)', R.label, F.nFingers, F.solidity));  % title
else                                              % for a dynamic sign
    plot(R.X(1,:), R.X(2,:), 'b.-'); axis ij equal; grid on;  % draw the normalized path
    title(sprintf('dynamic: %s  (DTW %.2f)', R.label, R.dist));  % title
end
end
