#!/bin/bash
# Schneidet die Einzelbilder mit der Tonspur zum fertigen Film: ./film.sh <ordner_f> <ton.wav> <ziel.mp4>
ffmpeg -y -loglevel error -framerate 24 -i "$1/%06d.png" -i "$2" -filter_complex "[1:a]volume=-1.5dB[a]" -map 0:v -map "[a]" \
  -c:v libx264 -preset slower -crf 15 -tune film -profile:v high -pix_fmt yuv420p -vf "scale=out_color_matrix=bt709:out_range=tv,setparams=color_primaries=bt709:color_trc=bt709:colorspace=bt709" \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:a aac -b:a 256k -movflags +faststart -shortest "$3"
ffprobe -v error -show_entries stream=codec_name,width,height,r_frame_rate,nb_frames,duration,pix_fmt -show_entries format=duration,size,bit_rate -of default=nw=1 "$3"
