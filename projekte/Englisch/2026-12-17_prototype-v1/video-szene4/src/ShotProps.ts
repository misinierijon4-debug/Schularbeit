export type ShotProps={
 shot:number;
 frame:number;
 frames:number;
 mouthOpen:(id:string,shotLocalFrame:number)=>number;
 activeLine?:string;
};
