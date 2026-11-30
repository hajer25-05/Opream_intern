const assetPathPrefix = "https://www.figma.com/api/mcp/asset/bf109ade-6843-45fc-ab5c-cf729f4d0505";
const imgVector112 = `${assetPathPrefix}/6bdd4.svg`;
const imgVector113 = `${assetPathPrefix}/482f1.svg`;
const imgSubtract = `${assetPathPrefix}/73c7c.svg`;
const imgUser = `${assetPathPrefix}/02c2c.svg`;
const imgArrowAltLeftAlt = `${assetPathPrefix}/0496e.svg`;

function CloseRingBrokenLine({ className }: { className?: string }) {
  return (
    <div className={className || "bg-white relative size-[25px]"} data-node-id="56:821" data-name="close_ring_broken_line">
      <div className="absolute inset-[37.5%]" data-node-id="56:822">
        <div className="absolute inset-[-9.6%]">
          <img alt="" className="block max-w-none size-full" src={imgVector112} />
        </div>
      </div>
      <div className="absolute flex inset-[37.5%] items-center justify-center" data-node-id="56:823" style={{ containerType: "size" }}>
        <div className="-scale-x-100 flex-none h-[100cqh] w-[100cqw]">
          <div className="relative size-full">
            <div className="absolute inset-[-9.6%]">
              <img alt="" className="block max-w-none size-full" src={imgVector113} />
            </div>
          </div>
        </div>
      </div>
      <div className="absolute flex inset-[-3.03%] items-center justify-center" data-node-id="56:824" style={{ containerType: "size" }}>
        <div className="flex-none h-[hypot(-50cqw,50cqh)] rotate-45 w-[hypot(50cqw,50cqh)]">
          <div className="relative size-full" data-name="Line">
            <div className="absolute h-[16.868px] left-[0.5px] top-[0.63px] w-[17px]" data-node-id="56:825" data-name="Subtract">
              <div className="absolute inset-[-2.96%_-2.94%]">
                <img alt="" className="block max-w-none size-full" src={imgSubtract} />
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

function ArrowAltLeftAlt({ className }: { className?: string }) {
  return (
    <div className={className || "absolute left-[calc(25%+15.5px)] size-[24px] top-[639px]"} data-node-id="56:827" data-name="Arrow_alt_left_alt">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgArrowAltLeftAlt} />
    </div>
  );
}

export default function ForgetPassword() {
  return (
    <div className="bg-white relative size-full" data-node-id="56:777" data-name="forget password">
      <CodeConnectSnippet data-node-id="56:778" data-name="Status bar - iPhone">
        {/* iOS and iPadOS 26 component */}
        <StatusBarIPhone textTime="9:41" time="9:41" />
      </CodeConnectSnippet>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal h-[27px] leading-[normal] left-[195px] not-italic text-[16px] text-[rgba(91,84,84,0.53)] text-center top-[323px] w-[390px]" data-node-id="56:779">
        Enter your academic email to receive password reset instructions.
      </p>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Bold'] font-bold h-[34px] leading-[normal] left-[195px] not-italic text-[28px] text-[color:var(--color-11,#1d4da1)] text-center top-[259px] w-[390px]" data-node-id="56:780">
        Froget password
      </p>
      <div className="absolute left-[calc(25%+72.5px)] overflow-clip rounded-[10px] size-[50px] top-[198px]" data-node-id="56:796">
        <CloseRingBrokenLine className="absolute bg-white left-[13px] size-[25px] top-[13px]" />
      </div>
      <div className="absolute bg-[rgba(29,77,161,0.26)] h-[43px] left-[16px] overflow-clip top-[368px] w-[358px]" data-node-id="56:817">
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[179.5px] not-italic text-[#5b5454] text-[16px] text-center top-[12px] whitespace-nowrap" data-node-id="56:818">
          Previous link expired or invalid?
        </p>
      </div>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[0] left-[89px] not-italic text-[#5b5454] text-[16px] text-center top-[441px] whitespace-nowrap" data-node-id="56:785">
        <span className="leading-[normal]">Academic Emai</span>
        <span className="leading-[normal]">l</span>
      </p>
      <div className="absolute border-[#5b5454] border-b border-solid content-stretch flex items-center left-[16px] overflow-clip p-[13px] rounded-[10px] top-[460px] w-[358px]" data-node-id="56:782">
        <div className="relative shrink-0 size-[24px]" data-node-id="56:783" data-name="User">
          <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgUser} />
        </div>
      </div>
      <div className="absolute bg-[var(--color-11,#1d4da1)] border border-[#eaf2ff] border-solid content-stretch flex items-center justify-center left-[14px] overflow-clip pl-[160px] pr-[169px] py-[16px] rounded-[10px] top-[559px] w-[360px]" data-node-id="56:792">
        <p className="[word-break:break-word] font-['Inter:Semi_Bold'] font-semibold leading-[normal] not-italic relative shrink-0 text-[16px] text-center text-white whitespace-nowrap" data-node-id="56:793">
          Send Reset Link
        </p>
      </div>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[calc(25%+92px)] not-italic text-[#5b5454] text-[16px] text-center top-[642px] whitespace-nowrap" data-node-id="56:819">
        Back to Login
      </p>
      <ArrowAltLeftAlt />
    </div>
  );
}
