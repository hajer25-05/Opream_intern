const assetPathPrefix = "https://www.figma.com/api/mcp/asset/7e332497-3cca-4a5a-9b40-4c7d92449c2f";
const imgUser = `${assetPathPrefix}/b7c25.svg`;
const imgFrame1 = `${assetPathPrefix}/acbbb.png`;
const imgUser1 = `${assetPathPrefix}/02c2c.svg`;
const imgUnlockLight = `${assetPathPrefix}/7f482.svg`;

function User({ className }: { className?: string }) {
  return (
    <div className={className || "relative size-[24px]"} data-node-id="6:58" data-name="User">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgUser} />
    </div>
  );
}

export default function Login() {
  return (
    <div className="bg-[var(--color-11,#1d4da1)] relative size-full" data-node-id="56:928" data-name="login">
      <CodeConnectSnippet data-node-id="56:929" data-name="Status bar - iPhone">
        {/* iOS and iPadOS 26 component */}
        <StatusBarIPhone textTime="9:41" time="9:41" />
      </CodeConnectSnippet>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal h-[34px] leading-[normal] left-[195px] not-italic text-[16px] text-center text-white top-[128px] w-[390px]" data-node-id="56:930">
        Welcome
      </p>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Bold'] font-bold h-[34px] leading-[normal] left-[195px] not-italic text-[28px] text-center text-white top-[158px] w-[390px]" data-node-id="56:931">
        Log in
      </p>
      <div className="absolute bg-white h-[615px] left-0 overflow-clip rounded-tl-[30px] rounded-tr-[30px] top-[229px] w-[390px]" data-node-id="56:932">
        <div className="absolute border-[#5b5454] border-b border-solid content-stretch flex gap-[10px] items-center left-[16px] overflow-clip p-[13px] rounded-[10px] top-[155px] w-[358px]" data-node-id="56:933">
          <div className="relative shrink-0 size-[24px]" data-node-id="56:934" data-name="User">
            <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgUser1} />
          </div>
          <User className="relative shrink-0 size-[24px]" />
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[0] left-[76px] not-italic text-[#5b5454] text-[16px] text-center top-[136px] whitespace-nowrap" data-node-id="56:936">
          <span className="leading-[normal]">Academic Emai</span>
          <span className="leading-[normal]">l</span>
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[53px] not-italic text-[#5b5454] text-[16px] text-center top-[250px] whitespace-nowrap" data-node-id="56:937">
          Password
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[0] left-[196px] not-italic text-[#1f1f24] text-[14px] text-center top-[580px] whitespace-nowrap" data-node-id="56:938">
          <span className="leading-[normal]">{`Need account activation? `}</span>
          <span className="leading-[normal] text-[#1d4da1]">Check your academic email.</span>
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[307px] not-italic text-[16px] text-[color:var(--color-11,#1d4da1)] text-center top-[417px] whitespace-nowrap" data-node-id="56:939">
          Forgot password?
        </p>
        <div className="absolute border-[#5b5454] border-b border-solid content-stretch flex gap-[10px] items-center left-[16px] overflow-clip pl-[13px] pr-[35px] py-[13px] rounded-[10px] top-[269px] w-[358px]" data-node-id="56:940">
          <div className="relative shrink-0 size-[24px]" data-node-id="56:941" data-name="Unlock_light">
            <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgUnlockLight} />
          </div>
          <User className="relative shrink-0 size-[24px]" />
        </div>
        <div className="absolute bg-[var(--color-11,#1d4da1)] border border-[#eaf2ff] border-solid content-stretch flex items-center justify-center left-[14px] overflow-clip px-[160px] py-[16px] rounded-[10px] top-[364px] w-[360px]" data-node-id="56:943">
          <p className="[word-break:break-word] font-['Inter:Semi_Bold'] font-semibold leading-[normal] not-italic relative shrink-0 text-[16px] text-center text-white whitespace-nowrap" data-node-id="56:944">
            Login
          </p>
        </div>
        <div className="absolute border border-[#5b5454] border-solid left-[23px] size-[25px] top-[330px]" data-node-id="56:945" />
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[108px] not-italic text-[16px] text-black text-center top-[333px] whitespace-nowrap" data-node-id="56:946">
          Remember me
        </p>
      </div>
      <div className="absolute left-[calc(25%+72.5px)] rounded-[10px] size-[50px] top-[62px]" data-node-id="56:947">
        <div className="absolute inset-0 overflow-hidden pointer-events-none rounded-[10px]">
          <img alt="" className="absolute h-[125%] left-[0.55%] max-w-none top-[-6.46%] w-full" src={imgFrame1} />
        </div>
      </div>
    </div>
  );
}
