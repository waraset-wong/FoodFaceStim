function out=noise_color(rgb,gray)
out=rgb;
if gray
    y=uint8(.299*double(rgb(:,:,1))+.587*double(rgb(:,:,2))+.114*double(rgb(:,:,3)));
    out=repmat(y,1,1,3);
end
end
