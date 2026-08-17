import { apiInitializer } from "discourse/lib/api";
import HeaderNewTopicButton from "../components/header-new-topic-button";

export default apiInitializer((api) => {
  api.headerIcons.add("new-topic", HeaderNewTopicButton, {
    before: "user-menu",
  });
});
