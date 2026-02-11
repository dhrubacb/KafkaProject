package org.dhrub.shared.dto;

import java.io.Serializable;

public record MsgBody(Long id, String name, Double price) implements Serializable {
}
